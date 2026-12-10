const { createHash, randomUUID } = require('node:crypto');

// Signals committed field changes on this process. An epoch change after a
// restart makes connected clients refresh from the authoritative endpoints.
const epoch = randomUUID();
const areas = new Map();
const listeners = new Set();
let revision = 0;

function publishRecordUpdate(areaIds) {
  revision++;
  for (const id of areaIds) areas.set(id, revision);
  for (const notify of listeners) notify();
}

function scopedRevision(areaIds) {
  const state = areaIds === null ? revision : [...areaIds].sort().map((id) => [id, areas.get(id) ?? 0]);
  return createHash('sha256').update(JSON.stringify([epoch, state])).digest('hex');
}

function waitForRecordUpdate(res, areaIds, after) {
  const current = scopedRevision(areaIds);
  if (after !== current) return Promise.resolve(current);

  return new Promise((resolve) => {
    function finish(value) {
      clearTimeout(timeout);
      listeners.delete(check);
      res.off('close', onClose);
      resolve(value);
    }

    function check() {
      const next = scopedRevision(areaIds);
      if (next !== after) finish(next);
    }

    const onClose = () => finish(null);
    const timeout = setTimeout(() => finish(after), 20_000);
    listeners.add(check);
    res.once('close', onClose);
    if (res.destroyed) onClose();
  });
}

module.exports = { publishRecordUpdate, waitForRecordUpdate };
