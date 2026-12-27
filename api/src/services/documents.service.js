const { randomUUID } = require('node:crypto');
const fs = require('node:fs/promises');
const path = require('node:path');
const config = require('../config');
const db = require('../db/pool');
const AppError = require('../utils/app-error');
const { writeAudit } = require('./audit.service');
const { lhwAreas } = require('./scope.service');
const { requireActivatedDevice } = require('./sync.service');

// M6 FE-2, LI-8: stores the image of a health report as a file and its name in
// health_documents.image_path. The data row must be on the server already. The
// original is kept: a second upload of the same report changes nothing, so the
// phone can safely repeat one whose answer it lost.
async function saveImage(user, id, bytes) {
  if (!Buffer.isBuffer(bytes) || bytes.length < 4 || bytes.readUIntBE(0, 3) !== 0xffd8ff) {
    throw new AppError(415, 'INVALID_IMAGE', 'Send the report as a JPEG image (Content-Type: image/jpeg)');
  }
  await db.withTransaction(async (client) => {
    const { areaId, previousAreaId } = await lhwAreas(client, user.id);
    await requireActivatedDevice(client, user.deviceId, user, { touch: true });
    const { rows: [document] } = await client.query(
      `SELECT image_path FROM health_documents
       WHERE id = $1 AND area_id = ANY($2) AND deleted_at IS NULL FOR UPDATE`,
      [id, [areaId, previousAreaId].filter(Boolean)],
    );
    if (!document) throw new AppError(404, 'NOT_FOUND', 'No health document with this ID in your area');
    if (document.image_path) return;

    // The ID is a validated UUID, so it is safe as a file name. The rename makes
    // the file appear complete or not at all.
    const name = `${id.toLowerCase()}.jpg`;
    const temporary = path.join(config.documentsDir, `${randomUUID()}.part`);
    await fs.mkdir(config.documentsDir, { recursive: true });
    try {
      await fs.writeFile(temporary, bytes, { mode: 0o600 });
      await fs.rename(temporary, path.join(config.documentsDir, name));
    } finally {
      await fs.rm(temporary, { force: true });
    }
    await client.query('UPDATE health_documents SET image_path = $2 WHERE id = $1', [id, name]);
    await writeAudit(client, {
      userId: user.id, deviceId: user.deviceId, action: 'edit', entityType: 'health_documents', entityId: id,
      details: { imageBytes: bytes.length },
    });
  });
}

module.exports = { saveImage };
