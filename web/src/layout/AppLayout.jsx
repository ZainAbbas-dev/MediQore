import { NavLink, Outlet, useLocation } from 'react-router-dom';
import { can, useAuth } from '../auth/context';
import { ADMIN_LINKS, MAIN_LINKS } from '../portal-navigation';
import NavIcon from './NavIcon';
import { LiveRecordsContext, useRecordFeed } from '../hooks/live-records';

const LIVE_PAGES = new Set(['/', '/women', '/alerts', '/activity', '/conflicts', '/children', '/polio']);

const renderLink = (link) => (
  <NavLink key={link.to} to={link.to} end={link.end}>
    <NavIcon name={link.icon} />
    {link.label}
  </NavLink>
);

export default function AppLayout() {
  const { user, logout, request } = useAuth();
  const { pathname } = useLocation();
  const liveRevision = useRecordFeed(request, LIVE_PAGES.has(pathname) && can(user, 'records.view'));
  const admin = ADMIN_LINKS.filter((link) => can(user, link.permission));

  return (
    <div className="layout">
      <aside className="sidebar">
        <div className="brand">
          <img className="brand-mark" src="/icons/mediqore-mark.png" alt="" width="36" height="36" />
          MediQore
        </div>
        <nav aria-label="Main">
          {MAIN_LINKS.filter((link) => can(user, link.permission)).map(renderLink)}
        </nav>
        {admin.length > 0 && (
          <nav aria-label="Administration">
            <div className="nav-heading">Administration</div>
            {admin.map(renderLink)}
          </nav>
        )}
        <div className="sidebar-footer">
          <div className="user">
            <div>{user?.fullName}</div>
            <div className="role">{user?.role}</div>
          </div>
          <button type="button" className="secondary sign-out" onClick={logout}>
            Sign out
          </button>
        </div>
      </aside>
      <main className="content">
        <LiveRecordsContext.Provider value={liveRevision}>
          <Outlet />
        </LiveRecordsContext.Provider>
      </main>
    </div>
  );
}
