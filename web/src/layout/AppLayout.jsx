import { NavLink, Outlet, useLocation } from 'react-router-dom';
import { can, useAuth } from '../auth/context';
import NavIcon from './NavIcon';
import { LiveRecordsContext, useRecordFeed } from '../hooks/live-records';

const LIVE_PAGES = new Set(['/', '/women', '/alerts', '/activity', '/conflicts', '/children', '/polio']);

// Portal frame: sidebar navigation and the signed-in user. Each Module 10
// screen adds its link here as it is built. Each link shows only when the
// account's role holds the page's permission (M10 FE-3); the API checks the same.
const MAIN_LINKS = [
  { to: '/', icon: 'dashboard', label: 'Dashboard', permission: 'records.view', end: true },
  { to: '/alerts', icon: 'alert', label: 'Alerts', permission: 'alerts.view' },
  { to: '/women', icon: 'women', label: 'Registered women', permission: 'records.view' },
  { to: '/children', icon: 'staff', label: 'Children', permission: 'records.view' },
  { to: '/polio', icon: 'map', label: 'Polio campaigns', permission: 'records.view' },
  { to: '/activity', icon: 'person', label: 'LHW activity', permission: 'records.view' },
  { to: '/reports', icon: 'report', label: 'Reports', permission: 'reports.view' },
  { to: '/conflicts', icon: 'conflicts', label: 'Sync conflicts', permission: 'conflicts.resolve' },
  { to: '/pin-reset', icon: 'key', label: 'PIN reset codes', permission: 'pin_reset.reply' },
];

const ADMIN_LINKS = [
  { to: '/admin/lhws', icon: 'person', label: 'LHW accounts', permission: 'accounts.manage' },
  { to: '/admin/staff', icon: 'staff', label: 'Supervisors and Admin', permission: 'staff.manage' },
  { to: '/admin/geography', icon: 'map', label: 'Geography', permission: 'geography.manage' },
  { to: '/admin/facilities', icon: 'hospital', label: 'Hospitals', permission: 'facilities.manage' },
  { to: '/admin/escalation-contacts', icon: 'alert', label: 'Escalation contacts', permission: 'escalation.manage' },
  { to: '/admin/campaign-rounds', icon: 'map', label: 'Campaign rounds', permission: 'campaigns.manage' },
  { to: '/admin/roles', icon: 'shield', label: 'Roles', permission: 'roles.manage' },
  { to: '/admin/audit', icon: 'history', label: 'Audit log', permission: 'audit.view' },
];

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
