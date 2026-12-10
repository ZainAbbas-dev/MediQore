const { publishRecordUpdate } = require('../services/record-updates');
const conflictsService = require('../services/conflicts.service');

async function list(req, res) {
  res.json(await conflictsService.list(req.user, req.query));
}

async function resolve(req, res) {
  const result = await conflictsService.resolve(req.user, req.params.id, req.body.resolution);
  publishRecordUpdate([result.conflict.areaId]);
  res.json(result);
}

module.exports = { list, resolve };
