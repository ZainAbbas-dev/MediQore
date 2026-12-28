import { useState } from 'react';

// Pages a list the browser already holds. A list that gets shorter (a search or
// a refresh) falls back to its last page.
export function usePaged(list, limit) {
  const [wanted, setWanted] = useState(0);
  const total = list?.length ?? 0;
  const offset = wanted < total ? wanted : Math.max(0, (Math.ceil(total / limit) - 1) * limit);
  return { rows: list?.slice(offset, offset + limit), pager: { total, limit, offset, onPage: setWanted } };
}
