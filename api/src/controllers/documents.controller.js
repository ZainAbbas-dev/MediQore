const documentsService = require('../services/documents.service');
const progressReportService = require('../services/progress-report.service');

async function uploadImage(req, res) {
  await documentsService.saveImage(req.user, req.params.id, req.body);
  res.status(204).end();
}

async function progressReport(req, res) {
  const { filename, bytes } = await progressReportService.create(req.user, req.params.id);
  res.set({ 'Content-Type': 'application/pdf', 'Content-Disposition': `attachment; filename="${filename}"` }).send(bytes);
}

module.exports = { uploadImage, progressReport };
