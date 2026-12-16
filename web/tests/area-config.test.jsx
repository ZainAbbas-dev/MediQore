import { fireEvent, screen, waitFor, within } from '@testing-library/react';
import { adminSession, mockApi, renderApp } from './helpers';

const areas = [
  { id: 'area-a', district: 'District A', tehsil: 'Tehsil A', unionCouncil: 'UC A', name: 'Area A' },
  { id: 'area-b', district: 'District B', tehsil: 'Tehsil B', unionCouncil: 'UC B', name: 'Area B' },
];
const contacts = '/area-config/escalation-contacts';
const campaigns = '/area-config/campaign-rounds';

it('saves an area contact with its supervisor and secondary numbers', async () => {
  let contact;
  mockApi({
    [`GET ${contacts}/options`]: [200, {
      areas,
      supervisors: [
        { userId: 'supervisor-a', areaId: 'area-a', fullName: 'Synthetic Supervisor', phone: '0301-0000001' },
        { userId: 'supervisor-b', areaId: 'area-a', fullName: 'Synthetic Alternate Supervisor', phone: null },
      ],
    }],
    [`GET ${contacts}`]: () => [200, { contacts: contact ? [contact] : [] }],
    [`PUT ${contacts}/area-a`]: ({ body }) => {
      contact = { id: 'contact-a', area: areas[0], ...JSON.parse(body) };
      return [201, { contact }];
    },
  });
  renderApp('/admin/escalation-contacts', { session: adminSession });

  const add = screen.getByRole('button', { name: 'Add escalation contact' });
  await waitFor(() => expect(add).toBeEnabled());
  fireEvent.click(add);
  const dialog = within(screen.getByRole('dialog'));
  fireEvent.change(dialog.getByLabelText('Area *'), { target: { value: 'area-a' } });
  fireEvent.change(dialog.getByLabelText('Assigned supervisor'), { target: { value: 'supervisor-a' } });
  expect(dialog.getByLabelText('Supervisor phone *')).toHaveValue('0301-0000001');
  fireEvent.change(dialog.getByLabelText('Assigned supervisor'), { target: { value: 'supervisor-b' } });
  expect(dialog.getByLabelText('Supervisor phone *')).toHaveValue('');
  fireEvent.change(dialog.getByLabelText('Assigned supervisor'), { target: { value: 'supervisor-a' } });
  fireEvent.change(dialog.getByLabelText('Secondary contact name'), { target: { value: 'Synthetic District Hospital' } });
  fireEvent.change(dialog.getByLabelText('Secondary contact phone'), { target: { value: '051 0000002' } });
  fireEvent.click(dialog.getByRole('button', { name: 'Save contact' }));
  expect(dialog.getByRole('alert')).toHaveTextContent('11-digit');
  expect(contact).toBeUndefined();

  fireEvent.change(dialog.getByLabelText('Secondary contact phone'), { target: { value: '042 00000002' } });
  fireEvent.click(dialog.getByRole('button', { name: 'Save contact' }));

  expect(await screen.findByText('Synthetic District Hospital')).toBeInTheDocument();
  expect(screen.getByText('04200000002')).toBeInTheDocument();
  expect(contact).toMatchObject({
    supervisorUserId: 'supervisor-a', supervisorPhone: '03010000001', secondaryPhone: '04200000002', escalateAfterMinutes: 15,
  });
});

it('creates a campaign with more than one target area', async () => {
  let round;
  mockApi({
    [`GET ${campaigns}/options`]: [200, { areas }],
    [`GET ${campaigns}`]: () => [200, { rounds: round ? [round] : [] }],
    [`POST ${campaigns}`]: ({ body }) => {
      const { areaIds, ...values } = JSON.parse(body);
      round = { id: 'round-a', ...values, areas: areas.filter((a) => areaIds.includes(a.id)), editable: true };
      return [201, { round }];
    },
  });
  renderApp('/admin/campaign-rounds', { session: adminSession });

  const add = screen.getByRole('button', { name: 'Add campaign round' });
  await waitFor(() => expect(add).toBeEnabled());
  fireEvent.click(add);
  const dialog = within(screen.getByRole('dialog'));
  fireEvent.change(dialog.getByLabelText('Round name *'), { target: { value: 'Synthetic Spring Round' } });
  fireEvent.change(dialog.getByLabelText('Start date *'), { target: { value: '2090-02-01' } });
  fireEvent.change(dialog.getByLabelText('End date *'), { target: { value: '2090-02-07' } });
  fireEvent.click(dialog.getByLabelText(/District A/));
  fireEvent.click(dialog.getByLabelText(/District B/));
  fireEvent.click(dialog.getByRole('button', { name: 'Save round' }));

  const row = (await screen.findByText('Synthetic Spring Round')).closest('tr');
  expect(row).toHaveTextContent('Area A');
  expect(row).toHaveTextContent('Area B');
  expect(round).toMatchObject({ startsOn: '2090-02-01', endsOn: '2090-02-07', areas });
});

it('blocks a supervisor from campaign administration even with a saved grant', async () => {
  const session = { ...adminSession, user: { ...adminSession.user, role: 'supervisor', permissions: ['campaigns.manage'] } };
  const fetchMock = mockApi({});
  renderApp('/admin/campaign-rounds', { session });

  expect(await screen.findByRole('heading', { name: 'Not available' })).toBeInTheDocument();
  expect(fetchMock).not.toHaveBeenCalled();
});

it('lets an admin update a round and confirm its removal', async () => {
  let round = {
    id: 'round-a', name: 'Original Round', startsOn: '2090-02-01', endsOn: '2090-02-07', areas: [areas[0]], editable: true,
  };
  mockApi({
    [`GET ${campaigns}/options`]: [200, { areas }],
    [`GET ${campaigns}`]: () => [200, { rounds: round ? [round] : [] }],
    [`PATCH ${campaigns}/round-a`]: ({ body }) => {
      const { areaIds, ...values } = JSON.parse(body);
      round = { ...round, ...values, areas: areas.filter(({ id }) => areaIds.includes(id)) };
      return [200, { round }];
    },
    [`DELETE ${campaigns}/round-a`]: () => {
      round = null;
      return [204, {}];
    },
  });
  renderApp('/admin/campaign-rounds', { session: adminSession });

  fireEvent.click(await screen.findByRole('button', { name: 'Edit Original Round' }));
  const form = within(screen.getByRole('dialog'));
  expect(form.getByLabelText('Start date *')).toHaveValue('2090-02-01');
  expect(form.getByLabelText(/District A/)).toBeChecked();
  fireEvent.change(form.getByLabelText('Round name *'), { target: { value: 'Updated Round' } });
  fireEvent.change(form.getByLabelText('End date *'), { target: { value: '2090-02-08' } });
  fireEvent.click(form.getByLabelText(/District B/));
  fireEvent.click(form.getByRole('button', { name: 'Save round' }));
  const row = (await screen.findByText('Updated Round')).closest('tr');
  expect(row).toHaveTextContent('Area B');
  expect(round).toMatchObject({ endsOn: '2090-02-08', areas });

  fireEvent.click(within(row).getByRole('button', { name: 'Delete Updated Round' }));
  const confirmation = within(screen.getByRole('dialog', { name: 'Delete Updated Round?' }));
  expect(confirmation.getByText(/next time their phones sync/)).toBeInTheDocument();
  fireEvent.click(confirmation.getByRole('button', { name: 'Delete' }));
  expect(await screen.findByText('No polio campaign rounds are configured.')).toBeInTheDocument();
});

it('offers Nutrition Rehabilitation Centre as a referral centre type', async () => {
  const districts = [{ id: 'district-a', name: 'District A', tehsils: [] }];
  let facility;
  mockApi({
    'GET /admin/facilities/geography': [200, { districts }],
    'GET /admin/hospitals': [200, { facilities: [] }],
    'GET /admin/referral-centres': () => [200, { facilities: facility ? [facility] : [] }],
    'POST /admin/referral-centres': ({ body }) => {
      const { districtId, areaId, ...values } = JSON.parse(body);
      facility = { id: 'facility-a', ...values, district: districts.find(({ id }) => id === districtId), area: areaId };
      return [201, { facility }];
    },
  });
  renderApp('/admin/facilities', { session: adminSession });

  fireEvent.click(screen.getByRole('tab', { name: 'Referral centres' }));
  fireEvent.click(await screen.findByRole('button', { name: 'Add referral centre' }));
  const dialog = within(screen.getByRole('dialog'));
  fireEvent.click(dialog.getByRole('button', { name: 'Nutrition Rehabilitation Centre (NRC)' }));
  fireEvent.change(dialog.getByLabelText('Name *'), { target: { value: 'Synthetic NRC' } });
  await dialog.findByRole('option', { name: 'District A' });
  fireEvent.change(dialog.getByLabelText('District *'), { target: { value: 'district-a' } });
  fireEvent.click(dialog.getByRole('button', { name: 'Add referral centre' }));

  expect(await screen.findByText('Synthetic NRC')).toBeInTheDocument();
  expect(facility.type).toBe('Nutrition Rehabilitation Centre');
});
