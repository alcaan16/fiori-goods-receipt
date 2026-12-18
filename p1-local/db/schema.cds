// p1-local · db/schema.cds · V1.0
// Replica local del modelo de P1 (zgr-goods-receipt) para desarrollar la app
// Fiori sin sistema SAP. Mismos nombres de entidades y campos que el servicio
// ZUI_GR_RECEIPT_O4 de RAP. La logica de verdad vive en el business object de P1.
namespace p1;

entity Receipt {
  key ReceiptUuid   : UUID;
      ReceiptNumber : String(10);
      SupplierId    : String(10);
      DeliveryNote  : String(20);
      ReceiptDate   : Date;
      PlantId       : String(4);
      OverallStatus : String(1) default '1';
      TotalQuantity : Decimal(13, 3);
      TotalUnit     : String(3);
      TotalWeight   : Decimal(13, 3);
      WeightUnit    : String(3);
      _Supplier     : Association to Supplier on _Supplier.SupplierId = SupplierId;
      _Item         : Composition of many Item on _Item._Receipt = $self;
}

entity Item {
  key ItemUuid         : UUID;
      _Receipt         : Association to Receipt;
      ItemNumber       : String(4);
      MaterialId       : String(18);
      QtyExpected      : Decimal(13, 3);
      WeightExpected   : Decimal(13, 3);
      QtyReceived      : Decimal(13, 3);
      WeightReceived   : Decimal(13, 3);
      BaseUnit         : String(3);
      WeightUnit       : String(3);
      QtyDeviation     : Decimal(13, 3);
      WeightDeviation  : Decimal(13, 3);
      DeviationPct     : Decimal(5, 2);
      DeviationReason  : String(4);
      DeviationNote    : String(80);
      ItemStatus       : String(1) default '1';
      _Material        : Association to Material on _Material.MaterialId = MaterialId;
      _DeviationReason : Association to DeviationReason on _DeviationReason.ReasonId = DeviationReason;
      _Batch           : Composition of many Batch on _Batch._Item = $self;
}

entity Batch {
  key BatchUuid      : UUID;
      _Item          : Association to Item;
      BatchNumber    : String(12);
      SupplierBatch  : String(20);
      ProductionDate : Date;
      ExpiryDate     : Date;
      QtyUnits       : Decimal(13, 3);
      BaseUnit       : String(3);
      QtyWeight      : Decimal(13, 3);
      WeightUnit     : String(3);
      BatchStatus    : String(1) default '1';
}

entity Supplier {
  key SupplierId   : String(10);
      SupplierName : String(60);
      Country      : String(2);
      IsActive     : Boolean;
}

entity Material {
  key MaterialId       : String(18);
      MaterialName     : String(60);
      BaseUnit         : String(3);
      WeightUnit       : String(3);
      IsCatchWeight    : Boolean;
      IsBatchManaged   : Boolean;
      ShelfLifeDays    : Integer;
      MinShelfLifePct  : Decimal(5, 2);
      WeightPerUnitMin : Decimal(13, 3);
      WeightPerUnitMax : Decimal(13, 3);
}

entity DeviationReason {
  key ReasonId    : String(4);
      Description : String(60);
      IsActive    : Boolean;
}

entity UnitOfMeasure {
  key UomCode     : String(3);
      Description : String(40);
      UomType     : String(1);
      IsActive    : Boolean;
}
