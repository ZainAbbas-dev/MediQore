// M1 FE-2: PIN reset reply codes. An LHW who forgot her PIN reads the 6-digit
// code on her phone to her supervisor, who picks her here, types the code and
// reads back the 8-digit reply. The phone checks the reply offline and keeps
// its data. Supervisors see the LHWs in their areas; admins see every LHW.
import { useEffect, useState } from 'react';
import { RequiredField, RequiredLegend } from '../components/RequiredField';
import { useAuth } from '../auth/context';

const formatTime = (value) => (value ? new Date(value).toLocaleString() : '–');

export default function PinResetPage() {
  const { request } = useAuth();
  const [lhws, setLhws] = useState(null);
  const [lhwId, setLhwId] = useState('');
  const [challenge, setChallenge] = useState('');
  const [reply, setReply] = useState(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState(null);

  useEffect(() => {
    request('/dashboard/filters')
      .then((data) => setLhws(data.lhws))
      .catch((err) => setError(err.message));
  }, [request]);

  async function handleSubmit(event) {
    event.preventDefault();
    setBusy(true);
    setError(null);
    setReply(null);
    try {
      setReply(await request('/pin-reset/reply-code', { method: 'POST', body: { lhwId, challenge: challenge.replace(/\s/g, '') } }));
      setChallenge('');
    } catch (err) {
      setError(
        err.code === 'NO_ACTIVATED_PHONE'
          ? 'This LHW has no activated phone. She needs a new activation code from an admin.'
          : err.code === 'VALIDATION_ERROR'
            ? 'Type the 6 digits shown on her phone.'
            : err.message,
      );
    } finally {
      setBusy(false);
    }
  }

  return (
    <>
      <h1>PIN reset codes</h1>
      <p className="muted">
        On the call, confirm the LHW’s identity and choose her account. Enter the 6-digit reset code from her
        Forgot PIN screen. She can enter the reply code offline and set her new PIN privately.
      </p>
      <form onSubmit={handleSubmit} className="stack narrow">
        <RequiredLegend />
        <RequiredField htmlFor="reset-lhw">LHW</RequiredField>
        <select id="reset-lhw" value={lhwId} onChange={(e) => setLhwId(e.target.value)} required>
          <option value="">Choose an LHW</option>
          {(lhws ?? []).map((lhw) => (
            <option key={lhw.id} value={lhw.id}>
              {lhw.lhwCode} · {lhw.fullName}
            </option>
          ))}
        </select>
        <RequiredField htmlFor="reset-challenge">6-digit reset code</RequiredField>
        <input
          id="reset-challenge"
          className="mono"
          inputMode="numeric"
          autoComplete="off"
          placeholder="6 digits"
          value={challenge}
          onChange={(e) => setChallenge(e.target.value)}
          pattern="\s*(\d\s*){6}"
          required
        />
        {error && (
          <p className="error" role="alert">
            {error}
          </p>
        )}
        <div className="actions">
          <button type="submit" disabled={busy}>
            Get reply code
          </button>
        </div>
      </form>
      {reply && (
        <section className="notice" aria-label="Reply code">
          <p>
            Reply code for <strong>{reply.lhw.fullName}</strong> ({reply.lhw.lhwCode}):
          </p>
          <p className="code">{reply.replyCode}</p>
          <p>Read this 8-digit reply code back to the LHW on the same call.</p>
          <p className="muted">
            It works only for the code you typed, on her phone activated on {formatTime(reply.device.activatedAt)}
            {reply.device.model ? ` (${reply.device.model})` : ''}. It is not shown again; this request is in the audit log.
          </p>
          <button type="button" className="secondary" onClick={() => setReply(null)}>
            Done
          </button>
        </section>
      )}
    </>
  );
}
