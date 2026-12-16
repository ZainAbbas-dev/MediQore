import { useState } from 'react';
import { RequiredField, RequiredLegend } from '../components/RequiredField';
import { Navigate, useLocation } from 'react-router-dom';
import { useAuth } from '../auth/context';
import { destinationAfterLogin } from '../portal-navigation';

const MESSAGES = {
  INVALID_CREDENTIALS: 'Username or password is incorrect.',
  PORTAL_ROLE: 'This portal is for supervisors and admins. LHWs use the mobile app.',
  NETWORK_ERROR: 'Cannot reach the server. Check that the API is running.',
};

export default function LoginPage() {
  const { token, user, login } = useAuth();
  const location = useLocation();
  const [username, setUsername] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState(null);
  const [busy, setBusy] = useState(false);

  if (token) return <Navigate to={destinationAfterLogin(user, location.state?.from)} replace />;

  async function handleSubmit(event) {
    event.preventDefault();
    setBusy(true);
    setError(null);
    try {
      await login(username.trim(), password);
    } catch (err) {
      setError(MESSAGES[err.code] || `Sign-in failed (${err.code || 'error'}).`);
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="login-page">
      <form className="login-card" onSubmit={handleSubmit}>
        <RequiredLegend />
        <h1 className="login-brand">
          <img src="/icons/mediqore-mark.png" alt="" width="56" height="56" />
          MediQore
        </h1>
        <p className="muted">Supervisor and admin portal</p>
        <RequiredField htmlFor="username">Username</RequiredField>
        <input id="username" autoComplete="username" value={username} onChange={(e) => setUsername(e.target.value)} required />
        <RequiredField htmlFor="password">Password</RequiredField>
        <input
          id="password"
          type="password"
          autoComplete="current-password"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          required
        />
        {error && (
          <p className="error" role="alert">
            {error}
          </p>
        )}
        <button type="submit" disabled={busy}>
          {busy ? 'Signing in…' : 'Sign in'}
        </button>
      </form>
    </div>
  );
}
