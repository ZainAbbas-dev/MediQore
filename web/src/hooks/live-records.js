import { createContext, useContext, useEffect, useState } from 'react';

export const LiveRecordsContext = createContext(null);

export function useLiveRecords() {
  return useContext(LiveRecordsContext);
}

// One authenticated long poll per visible portal tab. The server sends an
// opaque revision, and the current page reloads its own filtered endpoints.
export function useRecordFeed(request, enabled) {
  const [revision, setRevision] = useState(null);

  useEffect(() => {
    if (!enabled) return undefined;
    let after;
    let controller;
    let retry;
    let stopped = false;

    async function poll() {
      if (stopped || controller || document.hidden) return;
      controller = new AbortController();
      const { signal } = controller;
      let delay = 350;
      try {
        const path = after ? `/dashboard/changes?after=${encodeURIComponent(after)}` : '/dashboard/changes';
        const update = await request(path, { signal });
        if (signal.aborted || !update.revision) return;
        after = update.revision;
        setRevision(after);
      } catch (error) {
        if (signal.aborted || error.status === 403 || error.status === 404) return;
        delay = 5000;
      } finally {
        controller = undefined;
      }
      if (!stopped && !document.hidden) retry = setTimeout(poll, delay);
    }

    function visibilityChanged() {
      clearTimeout(retry);
      if (document.hidden) controller?.abort();
      else if (!controller) poll();
      else retry = setTimeout(poll, 350);
    }

    document.addEventListener('visibilitychange', visibilityChanged);
    poll();
    return () => {
      stopped = true;
      clearTimeout(retry);
      controller?.abort();
      document.removeEventListener('visibilitychange', visibilityChanged);
    };
  }, [request, enabled]);

  return enabled ? revision : null;
}
