const householdsService = require('../services/households.service');

async function list(req, res) {
  res.json(await householdsService.listForPortal(req.user, req.query));
}

module.exports = { list };
