// M10 FE-1 (performance): one page of a long list at a time.
export default function Pager({ total, limit, offset, onPage, label }) {
  if (total <= limit && offset === 0) return null;
  return (
    <nav className="header-controls pager" aria-label={label}>
      <button type="button" className="secondary" disabled={offset === 0} onClick={() => onPage(Math.max(0, offset - limit))}>
        Previous
      </button>
      <span className="muted" aria-live="polite">
        {total > offset ? `${offset + 1}–${Math.min(offset + limit, total)} of ${total}` : `0 of ${total}`}
      </span>
      <button type="button" className="secondary" disabled={offset + limit >= total} onClick={() => onPage(offset + limit)}>
        Next
      </button>
    </nav>
  );
}
