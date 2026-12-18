// p1-local · srv/annotations.cds · V1.1
// Traduccion a CDS de CAP de las metadata extensions de p1-rap (cambios para P1):
// mismas etiquetas, facetas, colores y side effects. Las disponibilidades de
// las acciones imitan el feature control de la BDEF de P1.
// ZC_GRReceiptTP, ZC_GRItemTP y ZC_GRBatchTP. Si se cambia una, se cambia la otra.
using ZUI_GR_RECEIPT_O4 as service from './service';

// ---------------------------------------------------------------- Entrada

annotate service.Receipt with @(
  UI.HeaderInfo         : {
    TypeName      : 'Entrada de mercancía',
    TypeNamePlural: 'Entradas de mercancía',
    Title         : { Value: ReceiptNumber },
    Description   : { Value: SupplierName }
  },
  UI.SelectionFields    : [ ReceiptNumber, SupplierId, DeliveryNote, ReceiptDate ],
  UI.PresentationVariant: {
    SortOrder     : [ { Property: ReceiptNumber, Descending: true } ],
    Visualizations: [ '@UI.LineItem' ]
  },
  UI.LineItem           : [
    { Value: ReceiptNumber, Label: 'Nº entrada' },
    { $Type: 'UI.DataFieldForAction', Action: 'ZUI_GR_RECEIPT_O4.postReceipt', Label: 'Registrar entrada' },
    { Value: SupplierId, Label: 'Proveedor' },
    { Value: DeliveryNote, Label: 'Albarán' },
    { Value: ReceiptDate, Label: 'Fecha de recepción' },
    { Value: OverallStatus, Label: 'Estado', Criticality: OverallStatusCriticality },
    { Value: TotalQuantity, Label: 'Total unidades' },
    { Value: TotalUnit, Label: 'Un.' },
    { Value: TotalWeight, Label: 'Peso total' },
    { Value: WeightUnit, Label: 'Un.' }
  ],
  UI.Identification     : [
    { Value: ReceiptNumber, Label: 'Nº entrada' },
    { $Type: 'UI.DataFieldForAction', Action: 'ZUI_GR_RECEIPT_O4.postReceipt', Label: 'Registrar entrada' },
    { Value: SupplierId, Label: 'Proveedor' },
    { Value: DeliveryNote, Label: 'Albarán' },
    { Value: ReceiptDate, Label: 'Fecha de recepción' },
    { Value: PlantId, Label: 'Centro' },
    { Value: OverallStatus, Label: 'Estado', Criticality: OverallStatusCriticality },
    { Value: TotalQuantity, Label: 'Total unidades' },
    { Value: TotalUnit, Label: 'Unidad base' },
    { Value: TotalWeight, Label: 'Peso total' },
    { Value: WeightUnit, Label: 'Unidad de peso' },
    { Value: WeightPerPiece, Label: 'Peso medio por pieza' }
  ],
  UI.DataPoint #OverallStatus : { Value: OverallStatus, Title: 'Estado', Criticality: OverallStatusCriticality },
  UI.DataPoint #TotalQuantity : { Value: TotalQuantity, Title: 'Total unidades' },
  UI.DataPoint #TotalWeight   : { Value: TotalWeight, Title: 'Peso total' },
  UI.DataPoint #WeightPerPiece: { Value: WeightPerPiece, Title: 'Peso medio por pieza' },
  UI.HeaderFacets       : [
    { $Type: 'UI.ReferenceFacet', ID: 'HeaderStatus', Target: '@UI.DataPoint#OverallStatus' },
    { $Type: 'UI.ReferenceFacet', ID: 'HeaderQuantity', Target: '@UI.DataPoint#TotalQuantity' },
    { $Type: 'UI.ReferenceFacet', ID: 'HeaderWeight', Target: '@UI.DataPoint#TotalWeight' },
    { $Type: 'UI.ReferenceFacet', ID: 'HeaderPerPiece', Target: '@UI.DataPoint#WeightPerPiece' }
  ],
  UI.Facets             : [
    { $Type: 'UI.ReferenceFacet', ID: 'General', Label: 'Datos generales', Target: '@UI.Identification' },
    { $Type: 'UI.ReferenceFacet', ID: 'Items', Label: 'Posiciones', Target: '_Item/@UI.LineItem' }
  ]
);

annotate service.Receipt with {
  ReceiptUuid              @UI.Hidden;
  ReceiptNumber            @readonly;
  SupplierId               @Common.Text: SupplierName  @Common.ValueList: {
    CollectionPath: 'Supplier',
    Parameters    : [
      { $Type: 'Common.ValueListParameterInOut', LocalDataProperty: SupplierId, ValueListProperty: 'SupplierId' },
      { $Type: 'Common.ValueListParameterDisplayOnly', ValueListProperty: 'SupplierName' }
    ]
  };
  SupplierName             @UI.Hidden;
  OverallStatus            @readonly  @Common.Text: OverallStatusText  @Common.TextArrangement: #TextOnly;
  OverallStatusText        @UI.Hidden;
  OverallStatusCriticality @UI.Hidden;
  TotalQuantity            @readonly;
  TotalWeight              @readonly;
  WeightPerPiece           @readonly;
}

annotate service.Receipt actions {
  postReceipt @Core.OperationAvailable: { $edmJson: { $Ne: [ { $Path: 'in/OverallStatus' }, '3' ] } };
}

// ------------------------------------------------------------- Posicion

annotate service.Item with @(
  UI.HeaderInfo                : {
    TypeName      : 'Posición',
    TypeNamePlural: 'Posiciones',
    Title         : { Value: ItemNumber },
    Description   : { Value: MaterialName }
  },
  UI.LineItem                  : [
    { Value: ItemNumber, Label: 'Pos.' },
    { $Type: 'UI.DataFieldForAction', Action: 'ZUI_GR_RECEIPT_O4.acceptDeviation', Label: 'Aceptar desviación' },
    { Value: MaterialId, Label: 'Material' },
    { Value: QtyReceived, Label: 'Uds. recibidas' },
    { Value: BaseUnit, Label: 'Un.' },
    { Value: WeightReceived, Label: 'Peso recibido' },
    { Value: WeightUnit, Label: 'Un.' },
    { Value: DeviationPct, Label: 'Desviación %', Criticality: ItemStatusCriticality },
    { Value: ItemStatus, Label: 'Estado', Criticality: ItemStatusCriticality }
  ],
  UI.Identification            : [
    { Value: ItemNumber, Label: 'Posición' },
    { $Type: 'UI.DataFieldForAction', Action: 'ZUI_GR_RECEIPT_O4.acceptDeviation', Label: 'Aceptar desviación' },
    { Value: MaterialId, Label: 'Material' },
    { Value: BaseUnit, Label: 'Unidad base' },
    { Value: WeightUnit, Label: 'Unidad de peso' },
    { Value: ItemStatus, Label: 'Estado', Criticality: ItemStatusCriticality }
  ],
  UI.FieldGroup #DeliveryNote  : { Data: [
    { Value: QtyExpected, Label: 'Unidades' },
    { Value: WeightExpected, Label: 'Peso' }
  ] },
  UI.FieldGroup #Scale         : { Data: [
    { Value: QtyReceived, Label: 'Unidades' },
    { Value: WeightReceived, Label: 'Peso' }
  ] },
  UI.FieldGroup #Deviation     : { Data: [
    { Value: QtyDeviation, Label: 'Unidades' },
    { Value: WeightDeviation, Label: 'Peso' },
    { Value: DeviationPct, Label: '%', Criticality: ItemStatusCriticality },
    { Value: DeviationReason, Label: 'Motivo' },
    { Value: DeviationNote, Label: 'Observación' }
  ] },
  UI.DataPoint #ItemStatus     : { Value: ItemStatus, Title: 'Estado', Criticality: ItemStatusCriticality },
  UI.DataPoint #DeviationPct   : { Value: DeviationPct, Title: 'Desviación %', Criticality: ItemStatusCriticality },
  UI.HeaderFacets              : [
    { $Type: 'UI.ReferenceFacet', ID: 'HeaderStatus', Target: '@UI.DataPoint#ItemStatus' },
    { $Type: 'UI.ReferenceFacet', ID: 'HeaderDeviation', Target: '@UI.DataPoint#DeviationPct' }
  ],
  UI.Facets                    : [
    { $Type: 'UI.ReferenceFacet', ID: 'General', Label: 'Datos de la posición', Target: '@UI.Identification' },
    { $Type: 'UI.CollectionFacet', ID: 'Quantities', Label: 'Cantidades', Facets: [
      { $Type: 'UI.ReferenceFacet', ID: 'DeliveryNote', Label: 'Albarán', Target: '@UI.FieldGroup#DeliveryNote' },
      { $Type: 'UI.ReferenceFacet', ID: 'Scale', Label: 'Báscula', Target: '@UI.FieldGroup#Scale' },
      { $Type: 'UI.ReferenceFacet', ID: 'Deviation', Label: 'Desviación', Target: '@UI.FieldGroup#Deviation' }
    ] },
    { $Type: 'UI.ReferenceFacet', ID: 'Batches', Label: 'Lotes', Target: '_Batch/@UI.PresentationVariant#ByExpiry' }
  ],
  // Mismo efecto que los side effects de la BDEF de P1: al tocar una cantidad
  // en borrador se vuelve a leer la posicion
  Common.SideEffects #Quantities: {
    SourceProperties: [ QtyExpected, WeightExpected, QtyReceived, WeightReceived ],
    TargetProperties: [ 'QtyDeviation', 'WeightDeviation', 'DeviationPct', 'ItemStatus', 'ItemStatusText', 'ItemStatusCriticality' ]
  }
);

annotate service.Item with {
  ItemUuid              @UI.Hidden;
  _Receipt              @UI.Hidden;
  ItemNumber            @readonly;
  MaterialId            @Common.Text: MaterialName  @Common.ValueList: {
    CollectionPath: 'Material',
    Parameters    : [
      { $Type: 'Common.ValueListParameterInOut', LocalDataProperty: MaterialId, ValueListProperty: 'MaterialId' },
      { $Type: 'Common.ValueListParameterDisplayOnly', ValueListProperty: 'MaterialName' }
    ]
  };
  MaterialName          @UI.Hidden;
  WeightPerUnitMin      @UI.Hidden;
  WeightPerUnitMax      @UI.Hidden;
  QtyDeviation          @readonly;
  WeightDeviation       @readonly;
  DeviationPct          @readonly;
  DeviationReason       @Common.Text: DeviationReasonText  @Common.ValueListWithFixedValues  @Common.ValueList: {
    CollectionPath: 'DeviationReason',
    Parameters    : [ { $Type: 'Common.ValueListParameterInOut', LocalDataProperty: DeviationReason, ValueListProperty: 'ReasonId' } ]
  };
  DeviationReasonText   @UI.Hidden;
  ItemStatus            @readonly  @Common.Text: ItemStatusText  @Common.TextArrangement: #TextOnly;
  ItemStatusText        @UI.Hidden;
  ItemStatusCriticality @UI.Hidden;
}

annotate service.Item actions {
  acceptDeviation @Core.OperationAvailable: { $edmJson: { $Eq: [ { $Path: 'in/ItemStatus' }, '2' ] } }
                  @Common.SideEffects: { TargetProperties: [ 'in/ItemStatus', 'in/ItemStatusText', 'in/ItemStatusCriticality', 'in/DeviationReason', 'in/DeviationNote' ], TargetEntities: [ in._Receipt ] }
  (
    ReasonId @title: 'Motivo'  @Common.ValueListWithFixedValues  @Common.ValueList: {
      CollectionPath: 'DeviationReason',
      Parameters    : [ { $Type: 'Common.ValueListParameterOut', LocalDataProperty: ReasonId, ValueListProperty: 'ReasonId' } ]
    },
    Note     @title: 'Observación'
  );
}

annotate service.DeviationReason with {
  ReasonId    @Common.Text: Description  @Common.TextArrangement: #TextFirst;
}

annotate service.Supplier with {
  SupplierId  @Common.Text: SupplierName;
}

annotate service.Material with {
  MaterialId  @Common.Text: MaterialName;
}

// ------------------------------------------------------------------ Lote

annotate service.Batch with @(
  UI.HeaderInfo                   : {
    TypeName      : 'Lote',
    TypeNamePlural: 'Lotes',
    Title         : { Value: BatchNumber },
    Description   : { Value: SupplierBatch }
  },
  // Ordenacion de pantalla por caducidad; P1 no implementa rotacion FEFO
  UI.PresentationVariant #ByExpiry: {
    SortOrder     : [ { Property: ExpiryDate, Descending: false } ],
    Visualizations: [ '@UI.LineItem' ]
  },
  UI.LineItem                     : [
    { Value: BatchNumber, Label: 'Lote interno' },
    { $Type: 'UI.DataFieldForAction', Action: 'ZUI_GR_RECEIPT_O4.blockBatch', Label: 'Bloquear lote' },
    { $Type: 'UI.DataFieldForAction', Action: 'ZUI_GR_RECEIPT_O4.releaseBatch', Label: 'Liberar lote' },
    { Value: SupplierBatch, Label: 'Lote proveedor' },
    { Value: ProductionDate, Label: 'Fabricación' },
    { Value: ExpiryDate, Label: 'Caducidad', Criticality: ExpiryCriticality },
    { Value: QtyUnits, Label: 'Unidades' },
    { Value: BaseUnit, Label: 'Un.' },
    { Value: QtyWeight, Label: 'Peso' },
    { Value: WeightUnit, Label: 'Un.' },
    { Value: BatchStatus, Label: 'Estado', Criticality: BatchStatusCriticality }
  ],
  UI.Identification               : [
    { Value: BatchNumber, Label: 'Lote interno' },
    { $Type: 'UI.DataFieldForAction', Action: 'ZUI_GR_RECEIPT_O4.blockBatch', Label: 'Bloquear lote' },
    { $Type: 'UI.DataFieldForAction', Action: 'ZUI_GR_RECEIPT_O4.releaseBatch', Label: 'Liberar lote' },
    { Value: SupplierBatch, Label: 'Lote proveedor' },
    { Value: ProductionDate, Label: 'Fabricación' },
    { Value: ExpiryDate, Label: 'Caducidad', Criticality: ExpiryCriticality },
    { Value: DaysToExpiry, Label: 'Días hasta caducidad', Criticality: ExpiryCriticality },
    { Value: QtyUnits, Label: 'Unidades' },
    { Value: BaseUnit, Label: 'Unidad base' },
    { Value: QtyWeight, Label: 'Peso' },
    { Value: WeightUnit, Label: 'Unidad de peso' },
    { Value: BatchStatus, Label: 'Estado', Criticality: BatchStatusCriticality }
  ],
  UI.DataPoint #BatchStatus       : { Value: BatchStatus, Title: 'Estado', Criticality: BatchStatusCriticality },
  UI.DataPoint #DaysToExpiry      : { Value: DaysToExpiry, Title: 'Días hasta caducidad', Criticality: ExpiryCriticality },
  UI.HeaderFacets                 : [
    { $Type: 'UI.ReferenceFacet', ID: 'HeaderStatus', Target: '@UI.DataPoint#BatchStatus' },
    { $Type: 'UI.ReferenceFacet', ID: 'HeaderExpiry', Target: '@UI.DataPoint#DaysToExpiry' }
  ],
  UI.Facets                       : [
    { $Type: 'UI.ReferenceFacet', ID: 'General', Label: 'Datos del lote', Target: '@UI.Identification' }
  ]
);

annotate service.Batch with {
  BatchUuid              @UI.Hidden;
  _Item                  @UI.Hidden;
  BatchNumber            @readonly;
  ExpiryDate             @readonly;
  DaysToExpiry           @readonly;
  ExpiryCriticality      @UI.Hidden;
  BatchStatus            @readonly  @Common.Text: BatchStatusText  @Common.TextArrangement: #TextOnly;
  BatchStatusText        @UI.Hidden;
  BatchStatusCriticality @UI.Hidden;
}

annotate service.Batch actions {
  blockBatch   @Core.OperationAvailable: { $edmJson: { $Ne: [ { $Path: 'in/BatchStatus' }, '2' ] } };
  releaseBatch @Core.OperationAvailable: { $edmJson: { $Ne: [ { $Path: 'in/BatchStatus' }, '1' ] } };
}

// ------------------------------------------------------- Etiquetas de campo
// Equivalen a @EndUserText.label en las proyecciones de P1. Sin ellas, la
// barra de filtros y la personalizacion de tablas ensenan el nombre tecnico.

annotate service.Receipt with {
  ReceiptNumber  @title: 'Nº entrada';
  SupplierId     @title: 'Proveedor';
  DeliveryNote   @title: 'Albarán';
  ReceiptDate    @title: 'Fecha de recepción';
  PlantId        @title: 'Centro';
  OverallStatus  @title: 'Estado';
  TotalQuantity  @title: 'Total unidades';
  TotalUnit      @title: 'Unidad base';
  TotalWeight    @title: 'Peso total';
  WeightUnit     @title: 'Unidad de peso';
  WeightPerPiece @title: 'Peso medio por pieza';
}

annotate service.Item with {
  ItemNumber      @title: 'Posición';
  MaterialId      @title: 'Material';
  QtyExpected     @title: 'Unidades albarán';
  WeightExpected  @title: 'Peso albarán';
  QtyReceived     @title: 'Unidades recibidas';
  WeightReceived  @title: 'Peso recibido';
  BaseUnit        @title: 'Unidad base';
  WeightUnit      @title: 'Unidad de peso';
  QtyDeviation    @title: 'Desviación unidades';
  WeightDeviation @title: 'Desviación peso';
  DeviationPct    @title: 'Desviación %';
  DeviationReason @title: 'Motivo';
  DeviationNote   @title: 'Observación';
  ItemStatus      @title: 'Estado';
}

annotate service.Batch with {
  BatchNumber    @title: 'Lote interno';
  SupplierBatch  @title: 'Lote proveedor';
  ProductionDate @title: 'Fabricación';
  ExpiryDate     @title: 'Caducidad';
  DaysToExpiry   @title: 'Días hasta caducidad';
  QtyUnits       @title: 'Unidades';
  BaseUnit       @title: 'Unidad base';
  QtyWeight      @title: 'Peso';
  WeightUnit     @title: 'Unidad de peso';
  BatchStatus    @title: 'Estado';
}

annotate service.Supplier with {
  SupplierId   @title: 'Proveedor';
  SupplierName @title: 'Nombre';
}

annotate service.Material with {
  MaterialId   @title: 'Material';
  MaterialName @title: 'Descripción';
}

annotate service.DeviationReason with {
  ReasonId    @title: 'Motivo';
  Description @title: 'Descripción';
}
