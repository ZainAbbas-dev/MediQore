// M10 FE-1 (Phase 1 base): dashboard counts, LHW activity and the filters of
// the map, for supervisors (their areas) and admins.
const { Router } = require('express');
const Joi = require('joi');
const validate = require('../middleware/validate');
const { authenticate, requirePermission } = require('../middleware/auth');
const { maternal } = require('../services/dashboard-maternal.service');
const dashboardController = require('../controllers/dashboard.controller');
const db = require('../db/pool');
const { managedAreaIds } = require('../services/scope.service');
const { waitForRecordUpdate } = require('../services/record-updates');

const router = Router();

// Common filters for the dashboard, map and LHW activity.
const placeQuery = Joi.object({
  districtId: Joi.string().guid(),
  tehsilId: Joi.string().guid(),
  unionCouncilId: Joi.string().guid(),
  lhwId: Joi.string().guid(),
  days: Joi.number().integer().min(1).max(366),
});

router.use(authenticate, requirePermission('records.view'));
router.get('/maternal', validate({ query: placeQuery.keys({
  limit: Joi.number().integer().min(1).max(50),
  offset: Joi.number().integer().min(0).max(10000),
}) }), async (req, res) => res.json(await maternal(req.user, req.query)));
router.get('/changes', validate({ query: Joi.object({ after: Joi.string().hex().length(64) }) }), async (req, res) => {
  const areaIds = await managedAreaIds(db, req.user);
  const revision = await waitForRecordUpdate(res, areaIds, req.query.after);
  if (revision !== null && !res.destroyed) res.json({ revision });
});
router.get('/summary', validate({ query: placeQuery }), dashboardController.summary);
router.get('/filters', dashboardController.filters);
router.get('/lhw-activity', validate({ query: placeQuery.keys({
  limit: Joi.number().integer().min(1).max(200).default(25),
  offset: Joi.number().integer().min(0).max(100000),
}) }), dashboardController.lhwActivity);

module.exports = router;
