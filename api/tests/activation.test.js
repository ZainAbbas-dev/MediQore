// M1 FE-2: activation of a phone with the admin's one-time code, sign-in
// again on an activated phone, the supervisor's PIN-reset reply code, refresh
// tokens, sign-out and login rate limiting.
const { randomUUID } = require('node:crypto');
const jwt = require('jsonwebtoken');
const request = require('supertest');
const { createApp } = require('../src/app');
const config = require('../src/config');
const { loginThrottle } = require('../src/services/login-throttle');
const activation = require('../src/services/activation.service');
const { hashToken } = require('../src/services/tokens.service');
const { describeDb, resetDatabase, createFixtures, tokenFor, closePool, query, PASSWORD } = require('./db');

const app = createApp();
// Shared test vector: the app's PIN-reset check must give the same reply code
// (mobile/test/auth/pin_reset_test.dart).
const VECTOR_REPLY = '26434093';

describeDb('sign-in from the app (M1 FE-2)', () => {
  let ids;

  const login = (body) => request(app).post('/api/v1/auth/login').send(body);
  const activate = (body) => request(app).post('/api/v1/auth/activate').send(body);
  const issueCode = (token, lhwId) =>
    request(app).post(`/api/v1/admin/lhws/${lhwId}/activation-code`).set('Authorization', `Bearer ${token}`);
  const replyCode = (token, body) =>
    request(app).post('/api/v1/pin-reset/reply-code').set('Authorization', `Bearer ${token}`).send(body);

  beforeAll(async () => {
    await resetDatabase();
    ids = await createFixtures();
    await query("UPDATE users SET phone = '0300 0000001' WHERE id = $1", [ids.supervisorA]);
    await query("INSERT INTO lhw_profiles (user_id, lhw_code, area_id) VALUES ($1, 'LHW-I', $2)", [ids.inactiveLhw, ids.areaA]);
  });

  beforeEach(() => loginThrottle.reset());

  afterAll(closePool);

  it('requires LHWs to sign in with a phone', async () => {
    const res = await login({ username: 'lhw.a', password: PASSWORD });

    expect(res.status).toBe(400);
    expect(res.body.error.code).toBe('DEVICE_REQUIRED');
  });

  it('signs in again with the password on an activated phone, with tokens, profile and the supervisor to call', async () => {
    const res = await login({ username: 'lhw.a', password: PASSWORD, deviceId: ids.deviceA });

    expect(res.status).toBe(200);
    expect(res.body).toMatchObject({
      status: 'ok',
      tokenType: 'Bearer',
      user: { id: ids.lhwA, role: 'lhw', lhwCode: 'LHW-A', areaId: ids.areaA, areaName: 'Area A' },
      supervisors: [{ name: 'Test supervisor.a', phone: '0300 0000001' }],
    });
    expect(res.body.refreshToken).toEqual(expect.any(String));
    expect(res.body.activationSecret).toBeUndefined();
    expect(new Date(res.body.refreshExpiresAt).getTime()).toBeGreaterThan(Date.now());
  });

  it('gives an LHW in an area without supervisors an empty contact list', async () => {
    const res = await login({ username: 'lhw.b', password: PASSWORD, deviceId: ids.deviceB });

    expect(res.body.supervisors).toEqual([]);
  });

  it('returns the edited supervisor phone on the next LHW session refresh', async () => {
    const first = await login({ username: 'lhw.a', password: PASSWORD, deviceId: ids.deviceA });
    expect(first.status).toBe(200);
    expect(first.body.supervisors).toEqual([{ name: 'Test supervisor.a', phone: '0300 0000001' }]);

    // The API stores phone numbers as 11 digits, whatever spacing the admin types.
    const updatedPhone = '03000000002';
    try {
      await request(app).patch(`/api/v1/admin/staff/${ids.supervisorA}`)
        .set('Authorization', `Bearer ${tokenFor(ids.admin, 'admin')}`)
        .send({ phone: '0300 0000002' }).expect(200);

      const refreshed = await request(app).post('/api/v1/auth/refresh')
        .send({ refreshToken: first.body.refreshToken }).expect(200);
      expect(refreshed.body.supervisors).toEqual([{ name: 'Test supervisor.a', phone: updatedPhone }]);
    } finally {
      await query('UPDATE users SET phone = $1 WHERE id = $2', ['0300 0000001', ids.supervisorA]);
    }
  });

  it('keeps the app for LHWs: a supervisor cannot sign in or activate with a phone', async () => {
    const signIn = await login({ username: 'supervisor.a', password: PASSWORD, deviceId: randomUUID() });
    const act = await activate({ username: 'supervisor.a', password: PASSWORD, activationCode: 'ABCD-EFGH', deviceId: randomUUID() });

    expect(signIn.status).toBe(403);
    expect(signIn.body.error.code).toBe('APP_FOR_LHWS');
    expect(act.body.error.code).toBe('APP_FOR_LHWS');
  });

  describe('activation codes', () => {
    it('are issued by an admin, shown once as XXXX-XXXX, valid 48 hours and stored only as a hash', async () => {
      const res = await issueCode(tokenFor(ids.admin, 'admin'), ids.lhwA);

      expect(res.status).toBe(201);
      expect(res.body.activationCode).toMatch(/^[A-HJ-NP-Z2-9]{4}-[A-HJ-NP-Z2-9]{4}$/);
      const hours = (new Date(res.body.expiresAt).getTime() - Date.now()) / 3_600_000;
      expect(hours).toBeGreaterThan(47.9);
      expect(hours).toBeLessThanOrEqual(48);
      expect(res.body.lhw.activationCodeExpiresAt).toBe(res.body.expiresAt);
      const { rows } = await query('SELECT code_hash, issued_by FROM activation_codes WHERE user_id = $1', [ids.lhwA]);
      expect(rows).toHaveLength(1);
      expect(rows[0].issued_by).toBe(ids.admin);
      expect(rows[0].code_hash).not.toContain(res.body.activationCode.replace('-', ''));
      const { rows: audit } = await query(
        `SELECT user_id, details FROM audit_log WHERE action = 'create' AND entity_type = 'activation_codes'`);
      expect(audit).toEqual([{ user_id: ids.admin, details: expect.objectContaining({ forUser: ids.lhwA }) }]);
      expect(JSON.stringify(audit)).not.toContain(res.body.activationCode.replace('-', ''));
    });

    it('cancel the earlier unused code when a new one is issued', async () => {
      const first = (await issueCode(tokenFor(ids.admin, 'admin'), ids.lhwB)).body.activationCode;
      const second = (await issueCode(tokenFor(ids.admin, 'admin'), ids.lhwB)).body.activationCode;
      const phone = randomUUID();

      const old = await activate({ username: 'lhw.b', password: PASSWORD, activationCode: first, deviceId: phone });
      expect(old.status).toBe(400);
      expect(old.body.error.code).toBe('ACTIVATION_CODE_INVALID');
      const activated = await activate({ username: 'lhw.b', password: PASSWORD, activationCode: second, deviceId: phone });
      expect(activated.status).toBe(200);
      // M2 FE-1: her fixture phone was activation 1, so this one is 2.
      expect(activated.body.activationNumber).toBe(2);
      const { rows: [device] } = await query('SELECT activation_number FROM devices WHERE id = $1', [phone]);
      expect(device.activation_number).toBe(2);
    });

    it('are for admins only, and only for active LHWs', async () => {
      const supervisor = await issueCode(tokenFor(ids.supervisorA, 'supervisor'), ids.lhwA);
      const inactive = await issueCode(tokenFor(ids.admin, 'admin'), ids.inactiveLhw);
      const unknown = await issueCode(tokenFor(ids.admin, 'admin'), randomUUID());

      expect(supervisor.status).toBe(403);
      expect(inactive.status).toBe(409);
      expect(unknown.status).toBe(404);
    });
  });

  describe('a new phone', () => {
    const phone = randomUUID();
    let code;
    let session;

    it('cannot sign in with the password alone', async () => {
      const res = await login({ username: 'lhw.a', password: PASSWORD, deviceId: phone });

      expect(res.status).toBe(403);
      expect(res.body.error.code).toBe('ACTIVATION_REQUIRED');
      const { rows } = await query('SELECT 1 FROM devices WHERE id = $1', [phone]);
      expect(rows).toHaveLength(0);
    });

    it('cannot sync before activation, even with a token naming it', async () => {
      const pull = await request(app)
        .get('/api/v1/sync/pull')
        .set('Authorization', `Bearer ${tokenFor(ids.lhwA, 'lhw', phone)}`);
      expect(pull.status).toBe(403);
      expect(pull.body.error.code).toBe('DEVICE_NOT_ALLOWED');
    });

    it('refuses a wrong activation code and counts it as a failed sign-in', async () => {
      code = (await issueCode(tokenFor(ids.admin, 'admin'), ids.lhwA)).body.activationCode;

      const res = await activate({ username: 'lhw.a', password: PASSWORD, activationCode: 'ZZZZ-ZZZZ', deviceId: phone });

      expect(res.status).toBe(400);
      expect(res.body.error.code).toBe('ACTIVATION_CODE_INVALID');
      const { rows: audit } = await query(
        `SELECT details FROM audit_log WHERE action = 'login' AND details->>'reason' = 'activation_code_invalid' AND details->>'deviceId' = $1`,
        [phone]);
      expect(audit).toHaveLength(1);
    });

    it('is activated by the right code, typed in lower case with a space, and gets its secret once', async () => {
      const typed = code.toLowerCase().replace('-', ' ');
      const res = await activate({ username: 'lhw.a', password: PASSWORD, activationCode: typed, deviceId: phone, deviceModel: 'Test phone' });

      expect(res.status).toBe(200);
      session = res.body;
      expect(session).toMatchObject({ status: 'ok', user: { id: ids.lhwA }, supervisors: [{ phone: '0300 0000001' }] });
      expect(Buffer.from(session.activationSecret, 'base64url')).toHaveLength(32);
      const { rows: [device] } = await query(
        'SELECT user_id, model, activated_at, activation_secret_ref FROM devices WHERE id = $1', [phone]);
      expect(device).toMatchObject({ user_id: ids.lhwA, model: 'Test phone' });
      expect(device.activated_at).not.toBeNull();
      expect(device.activation_secret_ref).not.toContain(session.activationSecret);
      const { rows: [used] } = await query(
        'SELECT consumed_at, device_id FROM activation_codes WHERE user_id = $1 AND consumed_at IS NOT NULL', [ids.lhwA]);
      expect(used.device_id).toBe(phone);
      const { rows: audit } = await query(
        `SELECT details FROM audit_log WHERE action = 'login' AND device_id = $1`, [phone]);
      expect(audit.map((a) => a.details.result)).toEqual(['activated']);
    });

    it('can sync and sign in again with the password from then on; the used code works only once', async () => {
      const pull = await request(app).get('/api/v1/sync/pull').set('Authorization', `Bearer ${session.accessToken}`);
      const again = await login({ username: 'lhw.a', password: PASSWORD, deviceId: phone });
      const reuse = await activate({ username: 'lhw.a', password: PASSWORD, activationCode: code, deviceId: randomUUID() });

      expect(pull.status).toBe(200);
      expect(again.status).toBe(200);
      expect(reuse.body.error.code).toBe('ACTIVATION_CODE_INVALID');
    });

    it("lets the area's supervisor give the reply code the phone expects for a forgotten PIN", async () => {
      const res = await replyCode(tokenFor(ids.supervisorA, 'supervisor'), { lhwId: ids.lhwA, challenge: '483 917' });

      expect(res.status).toBe(200);
      const secret = Buffer.from(session.activationSecret, 'base64url');
      expect(res.body.replyCode).toBe(activation.replyCode(secret, '483917'));
      expect(res.body.replyCode).toMatch(/^\d{8}$/);
      expect(res.body).toMatchObject({ lhw: { id: ids.lhwA, lhwCode: 'LHW-A' }, device: { model: 'Test phone' } });
      const { rows: audit } = await query(
        `SELECT user_id, details FROM audit_log WHERE entity_type = 'pin_reset_codes'`);
      expect(audit).toEqual([{ user_id: ids.supervisorA, details: { forUser: ids.lhwA, deviceId: phone } }]);
      expect(JSON.stringify(audit)).not.toContain(res.body.replyCode);
    });
  });

  describe('PIN-reset reply codes', () => {
    it('denies an admin even if an earlier permission override granted PIN resets', async () => {
      await query("INSERT INTO role_permissions (role, permission, granted, updated_by) VALUES ('admin', 'pin_reset.reply', true, $1)", [ids.admin]);
      try {
        const res = await replyCode(tokenFor(ids.admin, 'admin'), { lhwId: ids.lhwA, challenge: '483917' });
        expect(res.status).toBe(403);
      } finally {
        await query("DELETE FROM role_permissions WHERE role = 'admin' AND permission = 'pin_reset.reply'");
      }
    });

    it('differ for each challenge', async () => {
      const a = await replyCode(tokenFor(ids.supervisorA, 'supervisor'), { lhwId: ids.lhwA, challenge: '000001' });
      const b = await replyCode(tokenFor(ids.supervisorA, 'supervisor'), { lhwId: ids.lhwA, challenge: '000002' });

      expect(a.body.replyCode).not.toBe(b.body.replyCode);
    });

    it('are refused outside the supervisor\'s areas, to LHWs, for a bad challenge and without an activated phone', async () => {
      const otherArea = await replyCode(tokenFor(ids.supervisorA, 'supervisor'), { lhwId: ids.lhwB, challenge: '123456' });
      const lhw = await replyCode(tokenFor(ids.lhwA, 'lhw', ids.deviceA), { lhwId: ids.lhwA, challenge: '123456' });
      const badChallenge = await replyCode(tokenFor(ids.supervisorA, 'supervisor'), { lhwId: ids.lhwA, challenge: '12345' });
      await query("UPDATE devices SET revoked_at = now() WHERE user_id = $1", [ids.inactiveLhw]);
      const noPhone = await replyCode(tokenFor(ids.supervisorA, 'supervisor'), { lhwId: ids.inactiveLhw, challenge: '123456' });

      expect(otherArea.status).toBe(404);
      expect(lhw.status).toBe(403);
      expect(badChallenge.status).toBe(400);
      expect(noPhone.status).toBe(404);
      expect(noPhone.body.error.code).toBe('NO_ACTIVATED_PHONE');
    });

    it('match the formula the app uses (shared test vector)', () => {
      const secret = Buffer.alloc(32, 7);
      expect(activation.replyCode(secret, '483917')).toBe(VECTOR_REPLY);
    });
  });

  it('refuses an expired activation code', async () => {
    const { body } = await issueCode(tokenFor(ids.admin, 'admin'), ids.lhwB);
    await query("UPDATE activation_codes SET created_at = now() - interval '49 hours', expires_at = now() - interval '1 hour' WHERE user_id = $1 AND consumed_at IS NULL AND revoked_at IS NULL", [ids.lhwB]);

    const res = await activate({ username: 'lhw.b', password: PASSWORD, activationCode: body.activationCode, deviceId: randomUUID() });

    expect(res.body.error.code).toBe('ACTIVATION_CODE_INVALID');
  });

  it('consumes one activation code only once when two phones activate concurrently', async () => {
    const { body } = await issueCode(tokenFor(ids.admin, 'admin'), ids.lhwB);
    const credentials = { username: 'lhw.b', password: PASSWORD, activationCode: body.activationCode };
    const devices = [randomUUID(), randomUUID()];

    const responses = await Promise.all(devices.map((deviceId) => activate({ ...credentials, deviceId })));

    expect(responses.map(({ status }) => status).sort()).toEqual([200, 400]);
    expect(responses.find(({ status }) => status === 400).body.error.code).toBe('ACTIVATION_CODE_INVALID');
    const { rows } = await query('SELECT id FROM devices WHERE id = ANY($1::uuid[])', [devices]);
    expect(rows).toEqual([{ id: devices[responses.findIndex(({ status }) => status === 200)] }]);
  });

  it('refuses a phone that belongs to another account', async () => {
    const signIn = await login({ username: 'lhw.b', password: PASSWORD, deviceId: ids.deviceA });
    const { body } = await issueCode(tokenFor(ids.admin, 'admin'), ids.lhwB);
    const act = await activate({ username: 'lhw.b', password: PASSWORD, activationCode: body.activationCode, deviceId: ids.deviceA });

    expect(signIn.status).toBe(403);
    expect(signIn.body.error.code).toBe('DEVICE_NOT_ALLOWED');
    expect(act.body.error.code).toBe('DEVICE_NOT_ALLOWED');
  });

  describe('refresh and sign-out', () => {
    it('keeps the original session deadline through rotation and a lost-response retry', async () => {
      const { body: first } = await login({ username: 'lhw.a', password: PASSWORD, deviceId: ids.deviceA });
      const deadline = new Date(Date.now() + 60_000);
      await query('UPDATE refresh_tokens SET expires_at = $1 WHERE token_hash = $2', [deadline, hashToken(first.refreshToken)]);
      const refresh = (refreshToken) => request(app).post('/api/v1/auth/refresh').send({ refreshToken });

      const rotated = await refresh(first.refreshToken);
      const retry = await refresh(first.refreshToken);
      const next = await refresh(retry.body.refreshToken);

      for (const rotation of [rotated, retry, next]) {
        expect(rotation.status).toBe(200);
        expect(rotation.body.refreshExpiresAt).toBe(deadline.toISOString());
      }
      const expiresAt = Math.floor(deadline.getTime() / 1000);
      const accessToken = jwt.verify(next.body.accessToken, config.jwt.accessSecret, { clockTimestamp: expiresAt - 1 });
      expect(accessToken).toMatchObject({ sub: ids.lhwA, did: ids.deviceA, exp: expiresAt });
      expect(() => jwt.verify(next.body.accessToken, config.jwt.accessSecret, { clockTimestamp: expiresAt }))
        .toThrow('jwt expired');
    });

    it('requires online sign-in once the original session expires', async () => {
      const { body: first } = await login({ username: 'lhw.a', password: PASSWORD, deviceId: ids.deviceA });
      const refresh = (refreshToken) => request(app).post('/api/v1/auth/refresh').send({ refreshToken });
      const rotation = await refresh(first.refreshToken);
      expect(rotation.status).toBe(200);
      await query('UPDATE refresh_tokens SET expires_at = now() - interval \'1 second\' WHERE token_hash = $1',
        [hashToken(rotation.body.refreshToken)]);

      expect((await refresh(rotation.body.refreshToken)).body.error.code).toBe('INVALID_REFRESH_TOKEN');
      const signIn = await login({ username: 'lhw.a', password: PASSWORD, deviceId: ids.deviceA });
      expect(signIn.status).toBe(200);
      expect(new Date(signIn.body.refreshExpiresAt).getTime() - Date.now()).toBeGreaterThan(
        (config.refreshTokenTtlDays - 1) * 86_400_000,
      );
    });

    it('swaps a refresh token for a new pair; an old token is refused once its replacement was used', async () => {
      const { body: first } = await login({ username: 'lhw.a', password: PASSWORD, deviceId: ids.deviceA });
      const refresh = (refreshToken) => request(app).post('/api/v1/auth/refresh').send({ refreshToken });

      const refreshed = await refresh(first.refreshToken);
      const next = await refresh(refreshed.body.refreshToken);
      const again = await refresh(first.refreshToken);

      expect(refreshed.status).toBe(200);
      expect(refreshed.body.refreshToken).not.toBe(first.refreshToken);
      expect(refreshed.body.user.areaId).toBe(ids.areaA);
      expect(next.status).toBe(200);
      expect(again.status).toBe(401);
      expect(again.body.error.code).toBe('INVALID_REFRESH_TOKEN');
    });

    it('accepts a just-replaced token again when the phone never got its replacement (M3 FE-2)', async () => {
      const { body: first } = await login({ username: 'lhw.a', password: PASSWORD, deviceId: ids.deviceA });
      const refresh = (refreshToken) => request(app).post('/api/v1/auth/refresh').send({ refreshToken });

      const lost = await refresh(first.refreshToken); // the answer never reached the phone
      const retry = await refresh(first.refreshToken);

      expect(retry.status).toBe(200);
      expect((await refresh(lost.body.refreshToken)).status).toBe(401); // the lost one no longer works
      expect((await refresh(retry.body.refreshToken)).status).toBe(200);
      expect((await refresh(first.refreshToken)).status).toBe(401); // its replacement has now been used
    });

    it('accepts it days later too while the replacement is unused: the phone may be offline for days', async () => {
      const { body: first } = await login({ username: 'lhw.a', password: PASSWORD, deviceId: ids.deviceA });
      const refresh = (refreshToken) => request(app).post('/api/v1/auth/refresh').send({ refreshToken });

      await refresh(first.refreshToken); // the phone gave up while the server was starting
      await query("UPDATE refresh_tokens SET revoked_at = now() - interval '3 days' WHERE replaced_by IS NOT NULL");
      const later = await refresh(first.refreshToken);
      expect(later.status).toBe(200);

      // Lost again, then the phone's next sync gets through: the chain goes on.
      await refresh(later.body.refreshToken);
      const again = await refresh(later.body.refreshToken);
      expect(again.status).toBe(200);
      expect((await refresh(again.body.refreshToken)).status).toBe(200);
      expect((await refresh(later.body.refreshToken)).status).toBe(401); // its replacement has now been used
    });

    it('does not bring back a replaced token after it expired, sign-out, deactivation or a password reset', async () => {
      const refresh = (refreshToken) => request(app).post('/api/v1/auth/refresh').send({ refreshToken });
      const lostOnce = async () => {
        const { body } = await login({ username: 'lhw.a', password: PASSWORD, deviceId: ids.deviceA });
        const replaced = await refresh(body.refreshToken);
        return { old: body.refreshToken, replacement: replaced.body.refreshToken };
      };

      const expired = await lostOnce();
      await query("UPDATE refresh_tokens SET expires_at = now() - interval '1 minute' WHERE replaced_by IS NOT NULL");
      expect((await refresh(expired.old)).status).toBe(401);

      const signedOut = await lostOnce();
      await request(app).post('/api/v1/auth/logout').send({ refreshToken: signedOut.replacement });
      expect((await refresh(signedOut.old)).status).toBe(401);

      const reset = await lostOnce();
      await query('UPDATE refresh_tokens SET revoked_at = now() WHERE user_id = $1 AND revoked_at IS NULL', [ids.lhwA]);
      expect((await refresh(reset.old)).status).toBe(401);
    });

    it('revokes the refresh token on sign-out', async () => {
      const { body } = await login({ username: 'supervisor.a', password: PASSWORD });

      const out = await request(app).post('/api/v1/auth/logout').send({ refreshToken: body.refreshToken });
      const res = await request(app).post('/api/v1/auth/refresh').send({ refreshToken: body.refreshToken });

      expect(out.status).toBe(204);
      expect(res.status).toBe(401);
      const { rows } = await query(
        `SELECT 1 FROM audit_log WHERE action = 'login' AND user_id = $1 AND details->>'result' = 'logout'`, [ids.supervisorA]);
      expect(rows).toHaveLength(1);
    });
  });

  describe('login rate limiting', () => {
    it('counts in-progress activation requests against the configured limit', async () => {
      const { body } = await issueCode(tokenFor(ids.admin, 'admin'), ids.lhwB);
      const wrongCode = body.activationCode === 'ZZZZ-ZZZZ' ? 'YYYY-YYYY' : 'ZZZZ-ZZZZ';
      const responses = await Promise.all(Array.from({ length: config.loginRateLimit.maxFailures + 1 }, () =>
        activate({ username: 'lhw.b', password: PASSWORD, deviceId: ids.deviceB, activationCode: wrongCode })));

      expect(responses.filter(({ status }) => status === 400)).toHaveLength(config.loginRateLimit.maxFailures);
      expect(responses.filter(({ status }) => status === 429)).toHaveLength(1);
    });

    it('blocks repeated failed activation-code checks even after a successful password sign-in', async () => {
      const issued = await issueCode(tokenFor(ids.admin, 'admin'), ids.lhwB);
      const code = issued.body.activationCode;
      const invalidCode = code === 'ZZZZ-ZZZZ' ? 'YYYY-YYYY' : 'ZZZZ-ZZZZ';
      const credentials = { username: 'lhw.b', password: PASSWORD, deviceId: ids.deviceB };
      for (let i = 0; i < config.loginRateLimit.maxFailures; i += 1) {
        expect((await activate({ ...credentials, activationCode: invalidCode })).status).toBe(400);
      }
      expect((await login(credentials)).status).toBe(200);

      const blocked = await activate({ ...credentials, activationCode: code });
      expect(blocked.status).toBe(429);
      expect(Number(blocked.headers['retry-after'])).toBeGreaterThan(0);
    });

    it('blocks a username from one address after five wrong passwords, even with the right one', async () => {
      for (let i = 0; i < 5; i += 1) {
        expect((await login({ username: 'supervisor.a', password: 'wrong' })).status).toBe(401);
      }

      const blocked = await login({ username: 'supervisor.a', password: PASSWORD });
      const other = await login({ username: 'admin', password: PASSWORD });

      expect(blocked.status).toBe(429);
      expect(blocked.body.error.code).toBe('TOO_MANY_ATTEMPTS');
      expect(Number(blocked.headers['retry-after'])).toBeGreaterThan(0);
      expect(other.status).toBe(200);
    });

    it('clears the count after a successful sign-in', async () => {
      for (let i = 0; i < 4; i += 1) await login({ username: 'supervisor.a', password: 'wrong' });
      expect((await login({ username: 'supervisor.a', password: PASSWORD })).status).toBe(200);
      for (let i = 0; i < 4; i += 1) await login({ username: 'supervisor.a', password: 'wrong' });

      expect((await login({ username: 'supervisor.a', password: PASSWORD })).status).toBe(200);
    });
  });
});
