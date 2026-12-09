// M10 FE-3: an admin may give a supervisor some administration permissions;
// they then work only on the supervisor's own areas. LHW onboarding and
// Polio Campaign configuration stay with admins (SRS FR18.2–3 and FR18.5).
const request = require('supertest');
const { createApp } = require('../src/app');
const rolePermissions = require('../src/services/role-permissions.service');
const { describeDb, resetDatabase, createFixtures, tokenFor, closePool, query } = require('./db');

const app = createApp();

describeDb('administration for supervisors (M10 FE-3)', () => {
  let ids;
  let admin;
  const as = (token) => ({
    get: (path) => request(app).get(`/api/v1${path}`).set('Authorization', `Bearer ${token}`),
    post: (path, body) => request(app).post(`/api/v1${path}`).set('Authorization', `Bearer ${token}`).send(body),
    patch: (path, body) => request(app).patch(`/api/v1${path}`).set('Authorization', `Bearer ${token}`).send(body),
    put: (path, body) => request(app).put(`/api/v1${path}`).set('Authorization', `Bearer ${token}`).send(body),
    delete: (path) => request(app).delete(`/api/v1${path}`).set('Authorization', `Bearer ${token}`),
  });

  afterAll(closePool);

  describe('administration given to a supervisor covers only their areas', () => {
    let supervisor;
    const grant = (permission, granted) =>
      admin.put('/admin/roles/permissions', { changes: [{ role: 'supervisor', permission, granted }] });

    beforeAll(async () => {
      await resetDatabase();
      ids = await createFixtures();
      admin = as(tokenFor(ids.admin, 'admin'));
      supervisor = as(tokenFor(ids.supervisorA, 'supervisor'));
      for (const permission of ['facilities.manage', 'audit.view']) await grant(permission, true);
    });



    it('keeps LHW onboarding and campaign configuration fixed to admins, including old grants', async () => {
      for (const permission of ['accounts.manage', 'campaigns.manage']) {
        const result = await grant(permission, true);
        expect(result.status).toBe(409);
        expect(result.body.error.code).toBe('PERMISSION_FIXED');
        // An override saved by an earlier version must no longer grant access.
        await query(
          "INSERT INTO role_permissions (role, permission, granted, updated_by) VALUES ('supervisor', $1, true, $2)",
          [permission, ids.admin],
        );
      }
      rolePermissions.forget();
      expect((await supervisor.get('/admin/lhws')).status).toBe(403);
      expect((await supervisor.post(`/admin/lhws/${ids.lhwA}/activation-code`)).status).toBe(403);
      expect((await supervisor.post(`/admin/lhws/${ids.lhwA}/reset-password`)).status).toBe(403);
      expect((await supervisor.patch(`/admin/lhws/${ids.lhwA}`, { areaId: ids.areaA })).status).toBe(403);
      expect((await supervisor.get('/area-config/campaign-rounds')).status).toBe(403);
      expect((await supervisor.post('/area-config/campaign-rounds')).status).toBe(403);
      expect((await admin.get('/admin/lhws')).status).toBe(200);
      expect((await admin.get('/area-config/campaign-rounds')).status).toBe(200);
    });

    it("hospitals: only the districts of their areas", async () => {
      const district = async (areaId) => (await query(
        `SELECT t.district_id FROM areas a JOIN union_councils uc ON uc.id = a.union_council_id
         JOIN tehsils t ON t.id = uc.tehsil_id WHERE a.id = $1`, [areaId])).rows[0].district_id;
      const [mine, other] = [await district(ids.areaA), await district(ids.areaB)];
      const elsewhere = await admin.post('/admin/hospitals', { name: 'Synthetic DHQ B', districtId: other });

      const created = await supervisor.post('/admin/hospitals', { name: 'Synthetic THQ A', districtId: mine });
      expect(created.status).toBe(201);
      expect((await supervisor.post('/admin/hospitals', { name: 'Synthetic X', districtId: other })).body.error.code).toBe('OUT_OF_AREA');
      const listed = (await supervisor.get('/admin/hospitals')).body.facilities.map((f) => f.name);
      expect(listed).toContain('Synthetic THQ A');
      expect(listed).not.toContain('Synthetic DHQ B');
      expect((await supervisor.patch(`/admin/hospitals/${elsewhere.body.facility.id}`, { name: 'Synthetic Y' })).status).toBe(404);
      expect((await supervisor.delete(`/admin/hospitals/${elsewhere.body.facility.id}`)).status).toBe(404);
    });

    it('audit log: only what they and the LHWs of their areas did', async () => {
      await admin.post(`/admin/lhws/${ids.lhwB}/reset-password`);
      const { rows: [{ district_id: districtId }] } = await query(
        'SELECT district_id FROM tehsils t JOIN union_councils uc ON uc.tehsil_id = t.id JOIN areas a ON a.union_council_id = uc.id WHERE a.id = $1',
        [ids.areaA],
      );
      expect((await supervisor.post('/admin/hospitals', { name: 'Synthetic Audit Hospital', districtId })).status).toBe(201);

      const entries = (await supervisor.get('/admin/audit')).body.entries;
      expect(entries.length).toBeGreaterThan(0);
      expect(entries.every((e) => [ids.supervisorA, ids.lhwA].includes(e.user?.id))).toBe(true);
    });
  });
});
