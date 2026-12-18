// p1-local · srv/service.js · V1.1
// Logica minima para que la replica se comporte como P1 en la interfaz:
// textos y colores de estado, peso medio por pieza, recalculo de la desviacion
// al teclear en borrador, totales al guardar y las cuatro acciones.
// Es un doble de pruebas del business object RAP, no su sustituto: las reglas
// completas (siete determinations y siete validations) viven en P1.
const cds = require('@sap/cds');
const ui = require('./ui-presentation');

const RECEIPT = { draft: '1', inReview: '2', posted: '3' };
const ITEM = { ok: '1', deviation: '2', accepted: '3' };
const BATCH = { free: '1', blocked: '2', inspection: '3' };

// Margen admitido en peso antes de considerar desviacion (lcl_const de P1)
const TOLERANCE_PERCENT = 1;
const MAX_PERCENT = 999.99;

const toNumber = (value) => (value === null || value === undefined ? 0 : Number(value));
const asArray = (rows) => (Array.isArray(rows) ? rows : rows ? [rows] : []);

// Misma regla que ZCL_GR_DEVIATION
function deviation(expected, received, tolerance = 0) {
  const absolute = toNumber(received) - toNumber(expected);
  if (toNumber(expected) === 0) {
    return { absolute, percent: 0, hasDeviation: absolute !== 0 };
  }
  let percent = Math.round((absolute / toNumber(expected)) * 100 * 100) / 100;
  percent = Math.max(-MAX_PERCENT, Math.min(MAX_PERCENT, percent));
  return { absolute, percent, hasDeviation: Math.abs(percent) > tolerance };
}

// Misma regla que calculateDeviation: el peso manda y una desviacion
// ya aceptada no vuelve a marcarse como pendiente
function recalculateItem(item) {
  const weight = deviation(item.WeightExpected, item.WeightReceived, TOLERANCE_PERCENT);
  const quantity = deviation(item.QtyExpected, item.QtyReceived);
  let status = ITEM.ok;
  if (item.ItemStatus === ITEM.accepted) status = ITEM.accepted;
  else if (weight.hasDeviation || quantity.hasDeviation) status = ITEM.deviation;
  return {
    QtyDeviation: quantity.absolute,
    WeightDeviation: weight.absolute,
    DeviationPct: weight.percent,
    ItemStatus: status
  };
}

function decorateReceipt(receipt) {
  if (!receipt) return;
  if ('OverallStatus' in receipt) {
    receipt.OverallStatusText = ui.receiptStatusText(receipt.OverallStatus);
    receipt.OverallStatusCriticality = ui.receiptStatusCriticality(receipt.OverallStatus);
  }
  if ('TotalWeight' in receipt || 'TotalQuantity' in receipt) {
    receipt.WeightPerPiece = ui.weightPerPiece(receipt.TotalWeight, receipt.TotalQuantity);
  }
  asArray(receipt._Item).forEach(decorateItem);
}

function decorateItem(item) {
  if (!item) return;
  if ('ItemStatus' in item) {
    item.ItemStatusText = ui.itemStatusText(item.ItemStatus);
    item.ItemStatusCriticality = ui.itemStatusCriticality(item.ItemStatus);
  }
  asArray(item._Batch).forEach(decorateBatch);
}

// Como RAP con result [1] $self: la respuesta de una accion lleva la clave
// completa, IsActiveEntity incluida, para que Fiori Elements refresque la
// instancia en pantalla sin volver a leerla.
function withDraftKey(row, target) {
  if (row) row.IsActiveEntity = !target.name.endsWith('.drafts');
  return row;
}

function decorateBatch(batch) {
  if (!batch) return;
  if ('BatchStatus' in batch) {
    batch.BatchStatusText = ui.batchStatusText(batch.BatchStatus);
    batch.BatchStatusCriticality = ui.batchStatusCriticality(batch.BatchStatus);
  }
  if ('ExpiryDate' in batch) {
    const today = ui.today();
    batch.DaysToExpiry = ui.daysToExpiry(batch.ExpiryDate, today);
    batch.ExpiryCriticality = ui.expiryCriticality(batch.ExpiryDate, today);
  }
}

module.exports = class ZUI_GR_RECEIPT_O4 extends cds.ApplicationService {
  init() {
    const { Receipt, Item, Batch } = this.entities;

    // Elementos virtuales, en activo y en borrador
    this.after('READ', [Receipt, Receipt.drafts], (rows) => asArray(rows).forEach(decorateReceipt));
    this.after('READ', [Item, Item.drafts], (rows) => asArray(rows).forEach(decorateItem));
    this.after('READ', [Batch, Batch.drafts], (rows) => asArray(rows).forEach(decorateBatch));

    // setInitialStatus
    this.before('NEW', Receipt.drafts, (req) => {
      req.data.OverallStatus = RECEIPT.draft;
      req.data.ReceiptDate ??= ui.today();
      req.data.PlantId ??= '1000';
    });

    // setItemNumber: de 10 en 10, con unidades del material
    this.before('NEW', Item.drafts, async (req) => {
      const receiptUuid = req.data._Receipt_ReceiptUuid;
      const siblings = await SELECT.from(Item.drafts).columns('ItemNumber').where({ _Receipt_ReceiptUuid: receiptUuid });
      const last = Math.max(0, ...siblings.map((s) => toNumber(s.ItemNumber)));
      req.data.ItemNumber = String(last + 10).padStart(4, '0');
      req.data.ItemStatus = ITEM.ok;
    });

    // calculateDeviation: al teclear una cantidad en borrador
    this.before('PATCH', Item.drafts, async (req) => {
      const fields = ['QtyExpected', 'WeightExpected', 'QtyReceived', 'WeightReceived', 'MaterialId'];
      if (!fields.some((field) => field in req.data)) return;
      const current = await SELECT.one.from(Item.drafts).where({ ItemUuid: req.data.ItemUuid });
      const merged = { ...current, ...req.data };
      if ('MaterialId' in req.data && req.data.MaterialId) {
        const material = await SELECT.one.from('ZUI_GR_RECEIPT_O4.Material').where({ MaterialId: req.data.MaterialId });
        if (material) {
          req.data.BaseUnit = material.BaseUnit;
          req.data.WeightUnit = material.WeightUnit;
        }
      }
      Object.assign(req.data, recalculateItem(merged));
    });

    // calculateBatchCode: lote interno AAAAMMDD + secuencial
    this.before('NEW', Batch.drafts, async (req) => {
      const today = ui.today().replaceAll('-', '');
      const sameDay = await SELECT.from(Batch.drafts).columns('BatchNumber').where({ BatchNumber: { like: `${today}%` } });
      req.data.BatchNumber = `${today}${String(sameDay.length + 1).padStart(4, '0')}`;
      req.data.BatchStatus = BATCH.free;
    });

    // setReceiptNumber y calculateHeaderTotals: al activar el borrador
    this.before(['CREATE', 'UPDATE'], Receipt, async (req) => {
      if (req.event === 'CREATE' && !req.data.ReceiptNumber) {
        const last = await SELECT.one.from(Receipt).columns('max(ReceiptNumber) as max');
        req.data.ReceiptNumber = String(toNumber(last?.max) + 1).padStart(10, '0');
      }
      const items = asArray(req.data._Item);
      if (items.length) {
        req.data.TotalQuantity = items.reduce((sum, item) => sum + toNumber(item.QtyReceived), 0);
        req.data.TotalWeight = items.reduce((sum, item) => sum + toNumber(item.WeightReceived), 0);
        req.data.TotalUnit = items[0].BaseUnit;
        req.data.WeightUnit = items[0].WeightUnit;
        if (items.some((item) => item.ItemStatus === ITEM.deviation) && req.data.OverallStatus !== RECEIPT.posted) {
          req.data.OverallStatus = RECEIPT.inReview;
        }
      }
    });

    // postReceipt: no se registra con desviaciones sin resolver
    this.on('postReceipt', Receipt, async (req) => {
      const { ReceiptUuid } = req.params[req.params.length - 1];
      const pending = await SELECT.one.from(Item).where({ _Receipt_ReceiptUuid: ReceiptUuid, ItemStatus: ITEM.deviation });
      if (pending) {
        return req.reject(409, 'Hay posiciones con desviación sin resolver: acéptalas con su motivo antes de registrar.');
      }
      await UPDATE(Receipt).where({ ReceiptUuid }).with({ OverallStatus: RECEIPT.posted });
      const receipt = await SELECT.one.from(Receipt).where({ ReceiptUuid });
      decorateReceipt(receipt);
      return withDraftKey(receipt, Receipt);
    });

    // acceptDeviation: no corrige el peso, deja constancia del motivo
    this.on('acceptDeviation', [Item, Item.drafts], async (req) => {
      const { ReasonId, Note } = req.data;
      if (!ReasonId) return req.reject(400, 'Indica el motivo de la desviación.');
      const target = req.target;
      // Fiori Elements llama a la accion por la ruta Receipt(...)/_Item(...):
      // la clave de la posicion es el ultimo parametro, no el primero
      const { ItemUuid } = req.params[req.params.length - 1];
      await UPDATE(target).where({ ItemUuid }).with({ ItemStatus: ITEM.accepted, DeviationReason: ReasonId, DeviationNote: Note });
      const item = await SELECT.one.from(target).where({ ItemUuid });
      decorateItem(item);
      return withDraftKey(item, target);
    });

    // blockBatch y releaseBatch
    const setBatchStatus = (status) => async (req) => {
      const target = req.target;
      const { BatchUuid } = req.params[req.params.length - 1];
      await UPDATE(target).where({ BatchUuid }).with({ BatchStatus: status });
      const batch = await SELECT.one.from(target).where({ BatchUuid });
      decorateBatch(batch);
      return withDraftKey(batch, target);
    };
    this.on('blockBatch', [Batch, Batch.drafts], setBatchStatus(BATCH.blocked));
    this.on('releaseBatch', [Batch, Batch.drafts], setBatchStatus(BATCH.free));

    return super.init();
  }
};

// Datos de demostracion con fechas relativas a hoy, como ZCL_GR_DATA_GENERATOR
cds.once('served', async () => {
  const db = await cds.connect.to('db');
  const today = ui.today();
  await db.run(UPDATE('p1.Receipt').with({ ReceiptDate: today }));
  const offsets = { '20260001-0000-4000-8000-000000000301': [-1, 7], '20260001-0000-4000-8000-000000000302': [-2, 8], '20260001-0000-4000-8000-000000000303': [-3, 9] };
  for (const [uuid, [production, expiry]] of Object.entries(offsets)) {
    const day = (n) => ui.addDays(today, n);
    const number = `${today.replaceAll('-', '')}${uuid.slice(-1).padStart(4, '0')}`;
    await db.run(UPDATE('p1.Batch').where({ BatchUuid: uuid }).with({ ProductionDate: day(production), ExpiryDate: day(expiry), BatchNumber: number }));
  }
});
