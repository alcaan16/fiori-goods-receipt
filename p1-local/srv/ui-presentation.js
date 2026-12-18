// p1-local · srv/ui-presentation.js · V1.1
// Copia en JavaScript de ZCL_GR_UI_PRESENTATION (p1-rap, cambios para P1).
// Escala de criticidad de Fiori: 0 neutro, 1 rojo, 2 amarillo, 3 verde.
const CRITICALITY = { neutral: 0, negative: 1, critical: 2, positive: 3 };
const EXPIRY_WARNING_DAYS = 2;

const RECEIPT_TEXT = { 1: 'Borrador', 2: 'En revisión', 3: 'Registrada' };
const RECEIPT_CRITICALITY = { 1: CRITICALITY.neutral, 2: CRITICALITY.critical, 3: CRITICALITY.positive };
const ITEM_TEXT = { 1: 'Sin desviación', 2: 'Con desviación', 3: 'Desviación aceptada' };
const ITEM_CRITICALITY = { 1: CRITICALITY.positive, 2: CRITICALITY.negative, 3: CRITICALITY.critical };
const BATCH_TEXT = { 1: 'Libre', 2: 'Bloqueado', 3: 'En inspección' };
const BATCH_CRITICALITY = { 1: CRITICALITY.positive, 2: CRITICALITY.negative, 3: CRITICALITY.critical };

const DAY_MS = 24 * 60 * 60 * 1000;

function today() {
  return new Date().toISOString().slice(0, 10);
}

function addDays(isoDate, days) {
  return new Date(Date.parse(isoDate) + days * DAY_MS).toISOString().slice(0, 10);
}

function daysToExpiry(expiryDate, todayDate) {
  if (!expiryDate) return 0;
  return Math.round((Date.parse(expiryDate) - Date.parse(todayDate)) / DAY_MS);
}

function expiryCriticality(expiryDate, todayDate) {
  if (!expiryDate) return CRITICALITY.neutral;
  const days = daysToExpiry(expiryDate, todayDate);
  if (days < 0) return CRITICALITY.negative;
  if (days <= EXPIRY_WARNING_DAYS) return CRITICALITY.critical;
  return CRITICALITY.positive;
}

function weightPerPiece(weight, quantity) {
  const pieces = Number(quantity);
  if (!pieces || pieces <= 0) return 0;
  return Math.round((Number(weight) / pieces) * 1000) / 1000;
}

module.exports = {
  CRITICALITY,
  today,
  addDays,
  daysToExpiry,
  expiryCriticality,
  weightPerPiece,
  receiptStatusText: (status) => RECEIPT_TEXT[status] ?? '',
  receiptStatusCriticality: (status) => RECEIPT_CRITICALITY[status] ?? CRITICALITY.neutral,
  itemStatusText: (status) => ITEM_TEXT[status] ?? '',
  itemStatusCriticality: (status) => ITEM_CRITICALITY[status] ?? CRITICALITY.neutral,
  batchStatusText: (status) => BATCH_TEXT[status] ?? '',
  batchStatusCriticality: (status) => BATCH_CRITICALITY[status] ?? CRITICALITY.neutral
};
