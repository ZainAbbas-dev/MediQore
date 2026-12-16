import { matchPath } from 'react-router-dom';
import { can } from './auth/context';

// The sidebar and post-login redirect use the same page permissions.
export const MAIN_LINKS = [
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

export const ADMIN_LINKS = [
  { to: '/admin/lhws', icon: 'person', label: 'LHW accounts', permission: 'accounts.manage' },
  { to: '/admin/staff', icon: 'staff', label: 'Supervisors and Admin', permission: 'staff.manage' },
  { to: '/admin/geography', icon: 'map', label: 'Geography', permission: 'geography.manage' },
  { to: '/admin/facilities', icon: 'hospital', label: 'Hospitals', permission: 'facilities.manage' },
  { to: '/admin/escalation-contacts', icon: 'alert', label: 'Escalation contacts', permission: 'escalation.manage' },
  { to: '/admin/campaign-rounds', icon: 'map', label: 'Campaign rounds', permission: 'campaigns.manage' },
  { to: '/admin/roles', icon: 'shield', label: 'Roles', permission: 'roles.manage' },
  { to: '/admin/audit', icon: 'history', label: 'Audit log', permission: 'audit.view' },
];

export function destinationAfterLogin(user, from) {
  const allowed = [...MAIN_LINKS, ...ADMIN_LINKS].filter(({ permission }) => can(user, permission));
  // Earlier versions saved just the pathname in the browser's history state.
  const pathname = typeof from === 'string' ? from : from?.pathname;
  const link = typeof pathname === 'string' && allowed.find(({ to }) => matchPath(to, pathname));
  if (link) return { pathname: link.to, search: from.search, hash: from.hash };
  return allowed[0]?.to ?? '/';
}
