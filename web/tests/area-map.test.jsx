import { render } from '@testing-library/react';
import L from 'leaflet';
import AreaMap from '../src/components/AreaMap';

// Leaflet itself, in jsdom: the map renders and draws one point per located household.
describe('AreaMap', () => {
  it('renders an empty map of Pakistan', () => {
    const { container } = render(<AreaMap households={[]} />);

    expect(container.querySelector('.leaflet-container')).toBeInTheDocument();
    expect(container.querySelectorAll('path.leaflet-interactive')).toHaveLength(0);
  });

  it('groups many nearby households into one numbered circle', () => {
    // jsdom gives the map no size, so fitting to the points would zoom in fully.
    const fit = jest.spyOn(L.Map.prototype, 'fitBounds').mockReturnThis();
    const households = Array.from({ length: 30 }, (_, n) => ({
      id: String(n), latitude: 33.68 + n / 1000, longitude: 73.04, riskLevel: n === 0 ? 'red' : 'green',
    }));
    const { container } = render(<AreaMap households={households} />);
    const circles = container.querySelectorAll('path.leaflet-interactive');
    expect(circles).toHaveLength(1);
    expect(circles[0]).toHaveAttribute('stroke', '#b42318'); // the highest risk inside
    expect(container.querySelector('.cluster-count')).toHaveTextContent('30');
    fit.mockRestore();
  });

  it('draws households that have GPS and skips those without', () => {
    const households = [
      { id: '1', latitude: 33.68, longitude: 73.04, village: 'A', householdNumber: 'H-1' },
      { id: '2', latitude: 33.69, longitude: 73.05, village: 'B', householdNumber: 'H-2' },
      { id: '3', latitude: null, longitude: null, village: 'C', householdNumber: 'H-3' },
    ];

    const { container } = render(<AreaMap households={households} />);

    expect(container.querySelectorAll('path.leaflet-interactive')).toHaveLength(2);
  });
});
