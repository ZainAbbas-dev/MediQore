// M10 FE-1: polio campaign progress (M7) and nutrition screening (M9) in short
// on the dashboard. The full lists are on the Polio campaigns and Children pages.
import { Link } from 'react-router-dom';

function ValueList({ rows }) {
  return (
    <div className="value-list">
      {rows.map(([label, value]) => <div key={label}><span>{label}</span><strong>{value ?? '–'}</strong></div>)}
    </div>
  );
}

export default function ChildHealthPanels({ polio, nutrition }) {
  if (!polio && !nutrition) return null;
  return (
    <div className="maternal-panels">
      {polio && (
        <section className="panel" aria-labelledby="polio-title">
          <h2 className="panel-title" id="polio-title">Polio campaign progress</h2>
          <ValueList rows={[
            ['Households visited', polio.householdsVisited],
            ['Children vaccinated', `${polio.childrenVaccinated} of ${polio.childrenEligible}`],
            ['Refusal households', polio.refusalHouseholds],
            ['Not available households', polio.notAvailableHouseholds],
            ['Partially covered households', polio.partialHouseholds],
            ['No OPV dose recorded', polio.noOpv],
          ]} />
          <div className="panel-footer"><Link className="action-link" to="/polio">View polio campaigns</Link></div>
        </section>
      )}
      {nutrition && (
        <section className="panel" aria-labelledby="nutrition-title">
          <h2 className="panel-title" id="nutrition-title">Nutrition screening</h2>
          <ValueList rows={[
            ['Children screened', nutrition.childrenScreened],
            ['SAM', nutrition.sam],
            ['MAM', nutrition.mam],
            ['Normal', nutrition.normal],
            ['Underweight', nutrition.underweight],
            ['Stunting', nutrition.stunting],
          ]} />
        </section>
      )}
    </div>
  );
}
