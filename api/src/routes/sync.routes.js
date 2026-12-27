// M3 FE-2: offline sync endpoints (P0-6).
const { Router, raw } = require('express');
const Joi = require('joi');
const validate = require('../middleware/validate');
const { authenticate, requirePermission } = require('../middleware/auth');
const { TABLES, dataSchema } = require('../sync/tables');
const syncController = require('../controllers/sync.controller');

const documentsController = require('../controllers/documents.controller');

const router = Router();

// Devices push their outbox in batches of about 100 (roadmap, Offline sync).
const MAX_BATCH = 100;

const uuidV4 = Joi.string().guid({ version: 'uuidv4' });
const pushTables = Object.entries(TABLES).filter(([, def]) => !def.pullOnly);

const recordSchema = Joi.object({
  table: Joi.string().valid(...pushTables.map(([table]) => table)).required(),
  id: uuidV4.required(),
  operationId: uuidV4,
  // The area the record was made in (M1 FE-3); without it, the LHW's current area.
  areaId: Joi.string().guid(),
  createdOnDevice: Joi.date().iso().required(),
  deleted: Joi.boolean().default(false),
  // The server version the edit was made on (M3 FE-2); a new record has none.
  baseVersion: Joi.number().integer().min(1),
  data: Joi.when('table', {
    switch: pushTables.map(([table, def]) => ({ is: table, then: dataSchema(def).required() })),
  }),
});

const pushSchema = Joi.object({
  deviceId: uuidV4.required(),
  records: Joi.array().items(recordSchema).min(1).max(MAX_BATCH).unique('id').required(),
});

const pullSchema = Joi.object({
  since: Joi.number().integer().min(0).default(0),
  limit: Joi.number().integer().min(1).max(500).default(100),
});

router.use(authenticate, requirePermission('sync'));
router.post('/push', validate({ body: pushSchema }), syncController.push);
router.get('/pull', validate({ query: pullSchema }), syncController.pull);
router.get('/config', validate({ query: Joi.object({ have: Joi.string().hex().length(64) }) }), syncController.config);

// M6 FE-2: the image of a health report, sent after its data row. The phone
// compresses it to well under this limit.
const MAX_IMAGE = '3mb';
const idSchema = validate({ params: Joi.object({ id: uuidV4.required() }) });
router.put('/documents/:id/image', idSchema, raw({ type: 'image/jpeg', limit: MAX_IMAGE }), documentsController.uploadImage);

// M6 FE-3: the bilingual progress report of a pregnancy, for the LHW to share.
router.get('/pregnancies/:id/progress-report', idSchema, documentsController.progressReport);

module.exports = router;
