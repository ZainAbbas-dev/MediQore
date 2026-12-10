const { publishRecordUpdate } = require('../services/record-updates');
const alerts = require('../services/alerts.service');

async function list(req, res) {
  res.json(await alerts.list(req.user, req.query));
}

async function acknowledge(req, res) {
  const result = await alerts.acknowledge(req.user, req.params.id);
  publishRecordUpdate([result.alert.areaId]);
  res.json(result);
}

async function subscribe(req, res) {
  res.json(await alerts.subscribe(req.user, req.body.token));
}

async function unsubscribe(req, res) {
  await alerts.unsubscribe(req.user, req.params.id);
  res.status(204).end();
}

module.exports = { list, acknowledge, subscribe, unsubscribe };
