import { fireEvent, screen, within } from '@testing-library/react';
import { adminSession, mockApi, renderApp, supervisorSession } from './helpers';
import { formatWhen } from '../src/format';

jest.mock('../src/components/AreaMap', () => function AreaMapStub() {
  return <div data-testid="area-map" />;
});

const woman = {
  id: '5d2c7a1e-8b3f-4c6d-9e0a-1b2c3d4e5f60',
  patientCode: 'LHW-00007-0003',
  name: 'Synthetic Woman',
  age: 26,
  husbandName: 'Synthetic Husband',
  contactNumber: '0000-1234567',
  areaId: 'a1',
  areaName: 'Area 0101-1',
  household: { id: 'h1', village: 'Dhok Syedan', address: 'House 12', latitude: 33.6844, longitude: 73.0479 },
  registeredBy: { lhwCode: 'LHW-00007', fullName: 'Sana Iqbal' },
  pregnancy: {
    registeredOn: '2026-10-01', monthAtRegistration: 3, status: 'active', estimatedDeliveryDate: '2027-04-08', eddBasis: 'lmp', gestationalWeeks: 16,
  },
  obstetricHistory: { previousPregnancies: 2, previousCSections: 1, stillbirths: 0, knownConditions: 'Asthma' },
  visits: { count: 4, lastVisitAt: '2026-10-03T06:30:00.000Z' },
  serverSeq: 12,
  syncedAt: '2026-10-01T10:00:00.000Z',
};

describe('registered women (M2, M10 FE-1)', () => {
  it("lists the women with their pregnancy file in short", async () => {
    mockApi({ 'GET /women': [200, { women: [woman], total: 1 }] });
    renderApp('/women', { session: supervisorSession });

    const row = (await screen.findByText('LHW-00007-0003')).closest('tr');
    for (const text of ['26', 'Area 0101-1', '2027-04-08', '16 weeks · from LMP', '2026-10-01', '2 / 1 / 0', 'Asthma', 'LHW-00007', 'Recorded', '4']) {
      expect(within(row).getByText(text)).toBeInTheDocument();
    }
    expect(within(row).getByText(formatWhen('2026-10-03T06:30:00.000Z', new Date(), { withTime: false }))).toBeInTheDocument();
    expect(within(row).getByText('Husband: Synthetic Husband')).toBeInTheDocument();
    expect(row).toHaveTextContent('Synthetic Woman');
    expect(row).toHaveTextContent('Dhok Syedan');
    expect(screen.getByText('Showing 1 of 1')).toBeInTheDocument();
  });

  it('shows the ANC contacts, the haemoglobin and an outcome that needs review (M6 FE-1, FE-2, FE-4)', async () => {
    const journey = {
      anc: { completed: 5, missed: 1 },
      haemoglobin: { valueGDl: 9.8, measuredOn: '2026-12-01', anaemia: 'moderate' },
    };
    const died = {
      ...woman, id: 'w2', patientCode: 'LHW-00007-0004',
      pregnancy: {
        ...woman.pregnancy, ...journey, status: 'closed', haemoglobin: null,
        outcome: { type: 'maternal_death', on: '2026-12-20', place: 'health_facility', needsReview: true },
      },
    };
    mockApi({ 'GET /women': [200, { women: [{ ...woman, pregnancy: { ...woman.pregnancy, ...journey, outcome: null } }, died], total: 2 }] });
    renderApp('/women', { session: supervisorSession });

    const row = (await screen.findByText('LHW-00007-0003')).closest('tr');
    expect(row).toHaveTextContent('5 / 1');
    expect(row).toHaveTextContent('9.8 g/dL');
    expect(row).toHaveTextContent('moderate anaemia · 2026-12-01');
    expect(row).not.toHaveTextContent('Needs your review');
    const closed = screen.getByText('LHW-00007-0004').closest('tr');
    expect(closed).toHaveTextContent('Maternal death, 2026-12-20');
    expect(within(closed).getByText('Needs your review')).toBeInTheDocument();
  });

  it('updates the visit count when a sync arrives while the list is open', async () => {
    let count = 0;
    let publish;
    const next = new Promise((resolve) => { publish = resolve; });
    mockApi({
      'GET /dashboard/changes': [200, { revision: 'one' }],
      'GET /dashboard/changes?after=one': () => next,
      'GET /women': () => [200, { women: [{ ...woman, visits: { count } }], total: 1 }],
    });
    renderApp('/women', { session: supervisorSession });
    const row = (await screen.findByText(woman.patientCode)).closest('tr');
    expect(within(row).getByText('0')).toBeInTheDocument();
    count = 1;
    publish([200, { revision: 'two' }]);
    expect(await within(row).findByRole('button', { name: 'Visits of Synthetic Woman' })).toHaveTextContent('1');
  });

  it("opens a woman's visits with vitals, blood sugar details and danger signs (M3 FE-1)", async () => {
    const visit = {
      id: 'v2', pregnancyId: 'p1', visitedAt: '2026-10-03T06:30:00.000Z',
      systolicBpMmhg: 150, diastolicBpMmhg: 96, weightKg: 58.5, temperatureC: 37.9, pulseBpm: 104,
      bloodSugarValue: 140, bloodSugarUnit: 'mg_dl', bloodSugarMeasuredOn: '2026-10-02', bloodSugarSource: 'glucometer', bloodSugarFasting: true,
      fetalMovement: 'reduced', swelling: true, bleeding: false, fever: true, anaemiaSigns: 'severe', urineSymptoms: false,
      convulsions: false, severeHeadache: true, blurredVision: true, severeAbdominalPain: false, fastBreathing: false, feverWithWeakness: false,
      recordedBy: { lhwCode: 'LHW-00007', fullName: 'Sana Iqbal' }, serverSeq: 40, syncedAt: '2026-10-03T07:00:00.000Z',
    };
    const earlier = {
      ...visit, id: 'v1', serverSeq: 31, bloodSugarValue: null, bloodSugarUnit: null, bloodSugarMeasuredOn: null,
      bloodSugarSource: null, severeHeadache: null, blurredVision: null, convulsions: null, severeAbdominalPain: null,
      fastBreathing: null, feverWithWeakness: null,
    };
    mockApi({
      'GET /women': [200, { women: [woman], total: 1 }],
      [`GET /women/${woman.id}/visits`]: [200, { visits: [visit, earlier] }],
    });
    renderApp('/women', { session: supervisorSession });

    fireEvent.click(await screen.findByRole('button', { name: 'Visits of Synthetic Woman' }));

    const dialog = screen.getByRole('dialog', { name: 'Visits of Synthetic Woman (LHW-00007-0003)' });
    const [latest, first] = await within(dialog).findAllByRole('article');
    expect(latest).toHaveTextContent('150/96 mmHg');
    expect(latest).toHaveTextContent('104 /min');
    expect(latest).toHaveTextContent('140 mg/dL (fasting, glucometer, 2026-10-02)');
    expect(latest).toHaveTextContent('Markedly reduced');
    expect(within(latest).getByText('Danger signs: Severe headache, Blurred vision')).toBeInTheDocument();
    expect(first).toHaveTextContent('Not tested');
    expect(first).toHaveTextContent('No danger sign answered yes (6 not asked).');
    expect(within(dialog).getByText(/decision support only \(LI-5\)/)).toBeInTheDocument();

    fireEvent.click(within(dialog).getByRole('button', { name: 'Close' }));
    expect(screen.queryByRole('dialog')).not.toBeInTheDocument();
  });

  it('searches through the API', async () => {
    const fetchMock = mockApi({
      'GET /women': [200, { women: [woman], total: 1 }],
      'GET /women?search=dhok': [200, { women: [], total: 0 }],
    });
    renderApp('/women', { session: adminSession });
    await screen.findByText('LHW-00007-0003');

    fireEvent.change(screen.getByLabelText('Search'), { target: { value: 'dhok' } });

    expect(await screen.findByText('No registered woman matches.')).toBeInTheDocument();
    expect(fetchMock.mock.calls.some(([url]) => url.endsWith('/women?search=dhok'))).toBe(true);
  });

  it('shows 50 women at a time and starts again from the first page on a search', async () => {
    const fetchMock = mockApi({
      'GET /women': [200, { women: [woman], total: 120, limit: 50, offset: 0 }],
      'GET /women?offset=50': [200, { women: [{ ...woman, id: 'w51', name: 'Fifty First' }], total: 120, limit: 50, offset: 50 }],
      'GET /women?search=zz': [200, { women: [], total: 0, limit: 50, offset: 0 }],
    });
    renderApp('/women', { session: supervisorSession });
    expect(await screen.findByText('1–50 of 120')).toBeInTheDocument();
    fireEvent.click(screen.getByRole('button', { name: 'Next' }));
    expect(await screen.findByText('Fifty First')).toBeInTheDocument();
    expect(screen.getByText('51–100 of 120')).toBeInTheDocument();
    fireEvent.change(screen.getByLabelText('Search'), { target: { value: 'zz' } });
    expect(await screen.findByText('No registered woman matches.')).toBeInTheDocument();
    expect(fetchMock.mock.calls.some(([url]) => url.includes('search=zz&offset'))).toBe(false);
  });

  it('says when nobody is registered yet', async () => {
    mockApi({ 'GET /women': [200, { women: [], total: 0 }] });
    renderApp('/women', { session: supervisorSession });

    expect(await screen.findByText('No women have been registered yet.')).toBeInTheDocument();
  });

  it('shows a home without GPS as not recorded', async () => {
    const noGps = {
      ...woman,
      household: { ...woman.household, latitude: null, longitude: null },
      obstetricHistory: null,
      visits: { count: 0, lastVisitAt: null },
    };
    mockApi({ 'GET /women': [200, { women: [noGps], total: 1 }] });
    renderApp('/women', { session: supervisorSession });

    const row = (await screen.findByText('LHW-00007-0003')).closest('tr');
    expect(within(row).getByText('Not recorded')).toBeInTheDocument();
  });

  it('is in the sidebar for supervisors and admins', async () => {
    mockApi({ 'GET /households': [200, { households: [] }], 'GET /dashboard/summary': [200, { registeredWomen: 0, visitsThisWeek: 0, pendingConflicts: 0 }] });
    renderApp('/', { session: supervisorSession });

    expect(await screen.findByRole('link', { name: 'Registered women' })).toBeInTheDocument();
  });
});
