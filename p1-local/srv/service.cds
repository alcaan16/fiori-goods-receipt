// p1-local · srv/service.cds · V1.0
// Misma ruta OData, mismos nombres de entidades, campos, acciones y parametros
// que el service binding ZUI_GR_RECEIPT_O4 de P1. Asi la app Fiori pasa de esta
// replica al sistema SAP cambiando solo la URL del backend.
using p1 from '../db/schema';

@path: '/sap/opu/odata4/sap/zui_gr_receipt_o4/srvd/sap/zui_gr_receipt_o4/0001'
service ZUI_GR_RECEIPT_O4 {

  @odata.draft.enabled
  entity Receipt as projection on p1.Receipt {
    *,
    _Supplier.SupplierName as SupplierName,
    virtual null           as OverallStatusText        : String(20),
    virtual null           as OverallStatusCriticality : Integer,
    virtual null           as WeightPerPiece           : Decimal(13, 3)
  } actions {
    action postReceipt() returns Receipt;
  };

  entity Item as projection on p1.Item {
    *,
    _Material.MaterialName       as MaterialName,
    _Material.WeightPerUnitMin   as WeightPerUnitMin,
    _Material.WeightPerUnitMax   as WeightPerUnitMax,
    _DeviationReason.Description as DeviationReasonText,
    virtual null                 as ItemStatusText        : String(20),
    virtual null                 as ItemStatusCriticality : Integer
  } actions {
    action acceptDeviation(ReasonId : String(4), Note : String(80)) returns Item;
  };

  entity Batch as projection on p1.Batch {
    *,
    virtual null as DaysToExpiry           : Integer,
    virtual null as ExpiryCriticality      : Integer,
    virtual null as BatchStatusText        : String(20),
    virtual null as BatchStatusCriticality : Integer
  } actions {
    action blockBatch() returns Batch;
    action releaseBatch() returns Batch;
  };

  @readonly entity Supplier        as projection on p1.Supplier;
  @readonly entity Material        as projection on p1.Material;
  @readonly entity DeviationReason as projection on p1.DeviationReason;
  @readonly entity UnitOfMeasure   as projection on p1.UnitOfMeasure;
}
