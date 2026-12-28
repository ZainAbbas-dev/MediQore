import { act, fireEvent, screen, within } from '@testing-library/react';
import { mockApi, renderApp, supervisorSession } from './helpers';
import { formatWhen } from '../src/format';

jest.mock('../src/components/AreaMap', () => function AreaMapStub({ households = [] }) {
  return <div data-testid="area-map">{households.length} on map</div>;
});

const household = {
  id: '0b7f8e2a-3c4d-4e5f-8a9b-1c2d3e4f5a6b',
  householdNumber: 'TEST-1',
  village: 'Test village',
  address: null,
  latitude: 33.6844,
  longitude: 73.0479,
  areaId: 'a1',
  areaName: 'Demo Area 1',
  unionCouncilName: 'UC 1',
  registeredBy: 'LHW-00007',
  serverSeq: 7,
  syncedAt: '2026-10-03T10:00:00.000Z',
  createdOnDevice: '2026-10-03T09:58:00.000Z',
};

const filters = {
  districts: [{ id: 'd1', name: 'Rawalpindi' }, { id: 'd2', name: 'Attock' }],
  tehsils: [
    { id: 't1', name: 'Gujar Khan', districtId: 'd1' },
    { id: 't3', name: 'Kahuta', districtId: 'd1' },
    { id: 't2', name: 'Fateh Jang', districtId: 'd2' },
  ],
  unionCouncils: [
    { id: 'uc1', name: 'UC 1', tehsilId: 't1', districtId: 'd1' },
    { id: 'uc3', name: 'UC 3', tehsilId: 't3', districtId: 'd1' },
    { id: 'uc2', name: 'UC 2', tehsilId: 't2', districtId: 'd2' },
  ],
  lhws: [
    { id: 'l1', lhwCode: 'LHW-00007', fullName: 'Sana Iqbal', unionCouncilId: 'uc1', tehsilId: 't1', districtId: 'd1' },
    { id: 'l2', lhwCode: 'LHW-00009', fullName: 'Hina Bibi', unionCouncilId: 'uc2', tehsilId: 't2', districtId: 'd2' },
  ],
};

const activity = {
  lhws: [{
    id: 'l1', lhwCode: 'LHW-00007', fullName: 'Sana Iqbal', isActive: true, area: 'Demo Area 1', unionCouncil: 'UC 1',
    district: 'Rawalpindi', visitsThisWeek: 3, visitsTotal: 41, womenRegistered: 12, lastVisitAt: '2026-10-04T05:00:00.000Z',
    lastSyncAt: '2026-10-04T06:00:00.000Z', lastLoginAt: null, referralsTotal: 4, referralsCompleted: 3, referralsOverdue: 1,
  }],
  total: 1, limit: 25, offset: 0,
};

const summary = { registeredWomen: 37, visitsThisWeek: 12, pendingConflicts: 2, lhws: 16, lhwsSyncedToday: 13 };
const maternal = {
  riskDistribution: { green: 4, yellow: 1, red: 1 },
  referrals: { total: 4, completed: 3, overdue: 1 },
  unacknowledgedAlerts: 1,
  highRisk: [{ id: 'risk-1', patientCode: 'TEST-1', name: 'Synthetic Case', area: 'Demo Area 1', emergency: true }],
  recentReferrals: [
    { id: 'f1', patientCode: 'TEST-3', name: 'Synthetic Referral', area: 'Demo Area 1', facility: 'Synthetic DHQ', attended: true, outcome: 'admitted' },
    { id: 'f2', patientCode: 'TEST-2', name: 'Synthetic Other', area: 'Demo Area 1', facility: null, attended: null, outcome: null },
  ],
  facilities: [],
  limit: 15,
  offset: 0,
};

const polio = {
  householdsVisited: 21, childrenEligible: 30, childrenVaccinated: 26, refusalHouseholds: 2,
  notAvailableHouseholds: 3, partialHouseholds: 1, noOpv: 5,
};
const nutrition = { screenings: 19, childrenScreened: 18, sam: 1, mam: 4, normal: 13, underweight: 6, stunting: 7 };

// The dashboard's answers; `overrides` replaces some of them.
function dashboardApi(overrides = {}) {
  return mockApi({
    'GET /dashboard/filters': [200, filters],
    'GET /dashboard/summary': [200, summary],
    'GET /alerts?emergencyOnly=true&limit=3': [200, { alerts: [] }],
    'GET /dashboard/lhw-activity': [200, activity],
    'GET /dashboard/maternal': [200, { ...maternal, riskDistribution: { green: 0, yellow: 0, red: 0 }, highRisk: [] }],
    'GET /inactivity': [200, { lhws: [] }],
    'GET /child-analytics/coverage': [200, { antigens: [], zeroDose: 0, coverageThreshold: 80 }],
    'GET /child-analytics/hotspots': [200, { households: [] }],
    'GET /households': [200, { households: [household], total: 1, located: 1 }],
    'GET /child-analytics/polio?limit=1': [200, { summary: polio }],
    'GET /child-analytics/nutrition': [200, nutrition],
    ...overrides,
  });
}

const requested = (fetchMock, path) => fetchMock.mock.calls.filter(([url]) => url.endsWith(path)).length;

describe('dashboard (M10 FE-1)', () => {
  afterEach(() => jest.useRealTimers());

  it('shows and acknowledges a recent emergency on the dashboard', async () => {
    const alert = {
      id: 'emergency-1', type: 'emergency', status: 'open',
      patient: { name: 'Dashboard patient', patientCode: 'TEST-2' },
      lhw: { name: 'Dashboard worker', code: 'LHW-0007' },
      triggeringSigns: ['vaginal_bleeding'], areaName: 'Demo Area 1', occurredAt: '2026-10-03T10:00:00.000Z',
    };
    let recorded = alert;
    dashboardApi({
      'GET /alerts?emergencyOnly=true&limit=3': () => [200, { alerts: [recorded] }],
      'POST /alerts/emergency-1/acknowledge': () => {
        recorded = { ...alert, status: 'acknowledged',
          acknowledgement: { acknowledgedAt: '2026-10-03T10:03:00.000Z', method: 'dashboard' } };
        return [200, { alert: recorded }];
      },
    });
    renderApp('/', { session: supervisorSession });
    const card = await screen.findByRole('article', { name: /Dashboard patient/ });
    expect(card).toHaveTextContent('Dashboard worker');
    expect(card).toHaveTextContent('Vaginal bleeding');
    fireEvent.click(within(card).getByRole('button', { name: 'Acknowledge' }));
    expect(await within(card).findByText('Acknowledged at')).toBeInTheDocument();
  });

  it('shows the cards, the households on the map and each LHW\'s activity (screen 20)', async () => {
    jest.useFakeTimers({ now: new Date('2026-10-04T12:00:00.000Z'), doNotFake: ['setTimeout', 'queueMicrotask', 'nextTick', 'setImmediate'] });
    const fetchMock = dashboardApi();

    renderApp('/', { session: supervisorSession });

    expect(await screen.findByText('1 on map')).toBeInTheDocument();
    expect(screen.getByRole('heading', { name: /Households with GPS/ })).toHaveTextContent('Households with GPS · 1');
    const card = (label) => screen.getByText(label, { selector: '.card-label' }).closest('.card');
    await screen.findByText('37');
    expect(card('Registered women')).toHaveTextContent('37');
    expect(card('Visits this week')).toHaveTextContent('12');
    expect(card('LHWs synced today')).toHaveTextContent('13of 16');
    const conflicts = screen.getByRole('link', { name: 'Sync conflicts to review' });
    expect(conflicts.closest('.card')).toHaveTextContent('2');
    expect(conflicts.closest('.card')).toHaveClass('attention');
    expect(conflicts).toHaveAttribute('href', '/conflicts');
    expect(conflicts).toHaveClass('card', 'card-link');
    expect(conflicts).toHaveTextContent('2');
    expect(screen.getByRole('link', { name: 'Unacknowledged alerts' })).toHaveClass('card', 'card-link');
    expect(screen.getByRole('link', { name: 'View all alerts' })).toHaveClass('action-link');

    const row = (await screen.findByText('Sana Iqbal')).closest('tr');
    for (const text of ['LHW-00007', '3', '41', '12', 'Never']) expect(within(row).getByText(text)).toBeInTheDocument();
    expect(row).toHaveTextContent('UC 1, Rawalpindi');
    expect(row).toHaveTextContent(/Today \d/);
    expect(row).not.toHaveClass('stale');
    expect(fetchMock.mock.calls[0][1].headers.Authorization).toBe('Bearer token-1');
  });

  it('shows polio progress and nutrition results, and each LHW\'s referral completion', async () => {
    dashboardApi();
    renderApp('/', { session: supervisorSession });
    const panel = async (name) => (await screen.findByRole('heading', { name })).closest('section');
    expect(await panel('Polio campaign progress')).toHaveTextContent('Children vaccinated26 of 30');
    expect(await panel('Polio campaign progress')).toHaveTextContent('No OPV dose recorded5');
    expect(await panel('Nutrition screening')).toHaveTextContent('SAM1MAM4');
    const row = screen.getByText('Sana Iqbal').closest('tr');
    expect(row).toHaveTextContent('3 of 4 (75%)');
    expect(row).toHaveTextContent('1 overdue');
    expect(screen.queryByText('Maternal deaths to review')).not.toBeInTheDocument();
    expect(screen.queryByRole('alert')).not.toBeInTheDocument();
  });

  it('opens the maternal deaths to review from the dashboard (M6 FE-4)', async () => {
    const fetchMock = dashboardApi({
      'GET /dashboard/summary': [200, { ...summary, maternalDeathsToReview: 2 }],
      'GET /women?needsReview=true': [200, { women: [], total: 0 }],
      'GET /women': [200, { women: [], total: 0 }],
    });
    renderApp('/', { session: supervisorSession });
    fireEvent.click(await screen.findByRole('link', { name: 'Maternal deaths to review' }));
    const only = await screen.findByLabelText('Maternal deaths to review');
    expect(only).toBeChecked();
    expect(await screen.findByText('No registered woman matches.')).toBeInTheDocument();
    fireEvent.click(only);
    expect(await screen.findByText('No women have been registered yet.')).toBeInTheDocument();
    expect(requested(fetchMock, '/women')).toBe(1);
  });

  it('says when the map cannot hold every household, and pages the LHW activity', async () => {
    const second = { ...activity.lhws[0], id: 'l9', lhwCode: 'LHW-00026', fullName: 'Second Page' };
    const fetchMock = dashboardApi({
      'GET /households': [200, { households: [household], total: 3200, located: 3000 }],
      'GET /dashboard/lhw-activity': [200, { ...activity, total: 26 }],
      'GET /dashboard/lhw-activity?offset=25': [200, { lhws: [second], total: 26, limit: 25, offset: 25 }],
    });
    renderApp('/', { session: supervisorSession });
    expect(await screen.findByRole('heading', { name: /1 of 3000, high-risk first/ })).toBeInTheDocument();
    const pages = within(await screen.findByRole('navigation', { name: 'LHW activity pages' }));
    expect(pages.getByText('1–25 of 26')).toBeInTheDocument();
    fireEvent.click(pages.getByRole('button', { name: 'Next' }));
    expect(await screen.findByText('Second Page')).toBeInTheDocument();
    expect(pages.getByRole('button', { name: 'Next' })).toBeDisabled();
    // The five-minute refresh and Reload keep the page she is on.
    fireEvent.click(screen.getByRole('button', { name: 'Reload' }));
    await act(async () => {});
    expect(requested(fetchMock, '/dashboard/lhw-activity?offset=25')).toBe(2);
    expect(requested(fetchMock, '/dashboard/lhw-activity')).toBe(1);
  });

  it('shows each recent referral with what became of it (M5 FE-3)', async () => {
    dashboardApi({ 'GET /dashboard/maternal': [200, maternal] });
    renderApp('/', { session: supervisorSession });
    const panel = (await screen.findByRole('heading', { name: 'Recent referrals' })).closest('section');
    expect(panel).toHaveTextContent('Synthetic DHQ');
    expect(panel).toHaveTextContent('Attended · Admitted');
    expect(panel).toHaveTextContent('Outcome not recorded yet');
  });

  it('shows maternal totals and filters child map layers using the underlying records', async () => {
    dashboardApi({
      'GET /dashboard/maternal': [200, maternal],
      'GET /child-analytics/coverage': [200, {
        antigens: [{ antigen: 'Penta', eligible: 4, fullyVaccinated: 2, percentage: 50, lowCoverage: true }],
        zeroDose: 2, coverageThreshold: 80,
      }],
      'GET /child-analytics/hotspots': [200, { households: [{ ...household, coverageGaps: 2, sam: 0, mam: 0, stunting: 1 }] }],
      'GET /inactivity': [200, { lhws: [{ id: 'l1', inactivity: { status: 'unusual_inactivity', visits: 0, historyWeeks: 6 } }] }],
    });
    renderApp('/', { session: supervisorSession });

    expect(await screen.findByText('Synthetic Case')).toBeInTheDocument();
    expect(screen.getByText('75%')).toBeInTheDocument();
    expect(screen.getByText('50%')).toBeInTheDocument();
    expect(screen.getByText('Red · Emergency')).toBeInTheDocument();
    expect(screen.getByRole('link', { name: 'Unacknowledged alerts' })).toHaveAttribute('href', '/alerts');
    expect(screen.getByText(/Unusual inactivity/)).toBeInTheDocument();

    fireEvent.change(screen.getByLabelText('Map layer'), { target: { value: 'highRisk' } });
    expect(screen.getByTestId('area-map')).toHaveTextContent('0 on map');
    fireEvent.change(screen.getByLabelText('Map layer'), { target: { value: 'nutrition' } });
    expect(screen.getByTestId('area-map')).toHaveTextContent('1 on map');
  });

  it('highlights an LHW who has not synced for two days or more', async () => {
    jest.useFakeTimers({ now: new Date('2026-10-08T12:00:00.000Z'), doNotFake: ['setTimeout', 'queueMicrotask', 'nextTick', 'setImmediate'] });
    const never = { ...activity.lhws[0], id: 'l2', lhwCode: 'LHW-00009', fullName: 'Hina Bibi', lastSyncAt: null };
    dashboardApi({ 'GET /dashboard/lhw-activity': [200, { lhws: [activity.lhws[0], never] }] });

    renderApp('/', { session: supervisorSession });

    const row = (await screen.findByText('Sana Iqbal')).closest('tr');
    expect(row).toHaveClass('stale');
    expect(row.querySelector('.stale-text')).toHaveTextContent('4 days ago');
    expect(screen.getByText('Hina Bibi').closest('tr')).toHaveClass('stale');
    expect(screen.getByText('Highlighted: no sync for 2 days or more.')).toBeInTheDocument();
  });

  it('filters the cards, the map and LHW activity by district, Union Council, LHW and period', async () => {
    const fetchMock = dashboardApi({
      'GET /households?districtId=d1': [200, { households: [] }],
      'GET /dashboard/summary?districtId=d1': [200, { ...summary, registeredWomen: 5 }],
      'GET /dashboard/lhw-activity?districtId=d1': [200, activity],
      'GET /households?districtId=d1&lhwId=l1': [200, { households: [household] }],
      'GET /dashboard/summary?districtId=d1&lhwId=l1': [200, summary],
      'GET /dashboard/lhw-activity?districtId=d1&lhwId=l1': [200, activity],
      'GET /households?districtId=d1&lhwId=l1&days=30': [200, { households: [] }],
      'GET /dashboard/summary?districtId=d1&lhwId=l1&days=30': [200, { ...summary, registeredWomen: 9 }],
      'GET /dashboard/lhw-activity?districtId=d1&lhwId=l1&days=30': [200, activity],
      'GET /dashboard/maternal?districtId=d1&lhwId=l1&days=30': [200, maternal],
      'GET /child-analytics/hotspots?districtId=d1&lhwId=l1&days=30': [200, { households: [] }],
    });
    renderApp('/', { session: supervisorSession });
    await screen.findByText('1 on map');
    await screen.findByRole('option', { name: 'Rawalpindi' });

    fireEvent.change(screen.getByLabelText('District'), { target: { value: 'd1' } });
    expect(await screen.findByText('No households match these filters.')).toBeInTheDocument();
    expect(await screen.findByText('5')).toBeInTheDocument();
    expect(requested(fetchMock, '/dashboard/lhw-activity?districtId=d1')).toBe(1);
    // Only the chosen district's Union Councils and LHWs are offered.
    expect(within(screen.getByLabelText('Union Council')).queryByRole('option', { name: 'UC 2' })).not.toBeInTheDocument();
    expect(within(screen.getByLabelText('LHW')).getAllByRole('option').map((o) => o.textContent)).toEqual(['All', 'LHW-00007 · Sana Iqbal']);

    fireEvent.change(screen.getByLabelText('LHW'), { target: { value: 'l1' } });
    expect(await screen.findByText('1 on map')).toBeInTheDocument();
    expect(requested(fetchMock, '/dashboard/summary?districtId=d1&lhwId=l1')).toBe(1);
    expect(requested(fetchMock, '/dashboard/lhw-activity?districtId=d1&lhwId=l1')).toBe(1);
    fireEvent.change(screen.getByLabelText('Period'), { target: { value: '30' } });
    expect(await screen.findByText('No households match these filters.')).toBeInTheDocument();
    expect(requested(fetchMock, '/households?districtId=d1&lhwId=l1&days=30')).toBe(1);
    expect(requested(fetchMock, '/dashboard/summary?districtId=d1&lhwId=l1&days=30')).toBe(1);
    expect(requested(fetchMock, '/dashboard/maternal?districtId=d1&lhwId=l1&days=30')).toBe(1);
    expect(screen.getByText('Synthetic Case')).toBeInTheDocument();

    fireEvent.click(screen.getByRole('button', { name: 'Clear filters' }));
    expect(await screen.findByText('1 on map')).toBeInTheDocument();
    expect(screen.getByLabelText('District')).toHaveValue('');
  });

  it('filters by tehsil, offering only its Union Councils and LHWs', async () => {
    const fetchMock = dashboardApi({
      'GET /households?districtId=d1': [200, { households: [household] }],
      'GET /dashboard/summary?districtId=d1': [200, summary],
      'GET /dashboard/lhw-activity?districtId=d1': [200, activity],
      'GET /households?districtId=d1&tehsilId=t3': [200, { households: [] }],
      'GET /dashboard/summary?districtId=d1&tehsilId=t3': [200, { ...summary, registeredWomen: 4 }],
      'GET /dashboard/lhw-activity?districtId=d1&tehsilId=t3': [200, { lhws: [] }],
    });
    renderApp('/', { session: supervisorSession });
    await screen.findByRole('option', { name: 'Rawalpindi' });

    fireEvent.change(screen.getByLabelText('District'), { target: { value: 'd1' } });
    expect(within(screen.getByLabelText('Tehsil')).getAllByRole('option').map((o) => o.textContent)).toEqual(['All', 'Gujar Khan', 'Kahuta']);
    fireEvent.change(screen.getByLabelText('Tehsil'), { target: { value: 't3' } });

    expect(await screen.findByText('4')).toBeInTheDocument();
    expect(requested(fetchMock, '/households?districtId=d1&tehsilId=t3')).toBe(1);
    expect(requested(fetchMock, '/dashboard/lhw-activity?districtId=d1&tehsilId=t3')).toBe(1);
    expect(within(screen.getByLabelText('Union Council')).getAllByRole('option').map((o) => o.textContent)).toEqual(['All', 'UC 3']);
    expect(within(screen.getByLabelText('LHW')).getAllByRole('option').map((o) => o.textContent)).toEqual(['All']);

    fireEvent.change(screen.getByLabelText('District'), { target: { value: 'd2' } });
    expect(screen.getByLabelText('Tehsil')).toHaveValue('');
  });

  it('updates the sync time and visits in place when a phone syncs', async () => {
    let count = 0;
    let publish;
    const next = new Promise((resolve) => { publish = resolve; });
    const before = '2026-10-04T06:00:00.000Z';
    const synced = '2026-10-05T06:00:00.000Z';
    dashboardApi({
      'GET /dashboard/changes': [200, { revision: 'before' }],
      'GET /dashboard/changes?after=before': () => next,
      'GET /dashboard/summary': () => [200, { ...summary, visitsThisWeek: count }],
      'GET /dashboard/lhw-activity': () => [200, { lhws: [
        { ...activity.lhws[0], lastSyncAt: count ? synced : before },
      ] }],
    });
    renderApp('/', { session: supervisorSession });
    const heading = await screen.findByText('Visits this week', { selector: '.card-label' });
    const visits = within(heading.closest('.card'));
    await visits.findByText('0');
    expect(await screen.findByRole('link', { name: 'View child register' })).toHaveClass('action-link');

    count = 1;
    publish([200, { revision: 'after' }]);
    await visits.findByText('1');
    const row = screen.getByText('Sana Iqbal').closest('tr');
    expect(row.cells[2]).toHaveTextContent(formatWhen(synced));
  });

  it('refreshes itself every five minutes and on Reload', async () => {
    jest.useFakeTimers();
    const fetchMock = dashboardApi();
    renderApp('/', { session: supervisorSession });
    await screen.findByText('1 on map');
    expect(requested(fetchMock, '/households')).toBe(1);

    await act(async () => {
      jest.advanceTimersByTime(5 * 60 * 1000);
    });
    expect(requested(fetchMock, '/households')).toBe(2);
    expect(requested(fetchMock, '/dashboard/summary')).toBe(2);

    fireEvent.click(screen.getByRole('button', { name: 'Reload' }));
    await act(async () => {});
    expect(requested(fetchMock, '/households')).toBe(3);
    expect(screen.getByText(/Updates after field sync/)).toBeInTheDocument();
  });

  it('says so when nothing has been synced yet', async () => {
    dashboardApi({ 'GET /households': [200, { households: [] }], 'GET /dashboard/lhw-activity': [200, { lhws: [] }] });

    renderApp('/', { session: supervisorSession });

    expect(await screen.findByText('No households have been synced yet.')).toBeInTheDocument();
    expect(await screen.findByText('No LHWs in these areas.')).toBeInTheDocument();
  });

  it('signs out when the session has expired', async () => {
    mockApi({ 'GET /households': [401, { error: { code: 'UNAUTHORIZED', message: 'Session expired or invalid' } }] });

    renderApp('/', { session: supervisorSession });

    expect(await screen.findByLabelText('Username *')).toBeInTheDocument();
  });

  it('shows an API error and still shows the parts that loaded', async () => {
    dashboardApi({ 'GET /households': [500, { error: { code: 'INTERNAL_ERROR', message: 'Something went wrong' } }] });

    renderApp('/', { session: supervisorSession });

    expect(await screen.findByRole('alert')).toHaveTextContent('Something went wrong');
    expect(await screen.findByText('Sana Iqbal')).toBeInTheDocument();
  });

  it('has a not-found page inside the layout', async () => {
    mockApi({});

    renderApp('/nowhere', { session: supervisorSession });

    expect(await screen.findByRole('heading', { name: 'Page not found' })).toBeInTheDocument();
    expect(screen.getByRole('navigation', { name: 'Main' })).toBeInTheDocument();
  });
});
