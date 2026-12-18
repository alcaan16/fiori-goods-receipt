@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Entrada de mercancia - Lote - Proyeccion'
@Metadata.allowExtensions: true
define view entity ZC_GRBatchTP
  as projection on ZR_GRBatchTP
{
  key BatchUuid,

      ItemUuid,
      ReceiptUuid,
      @EndUserText.label: 'Lote interno'
      BatchNumber,
      @EndUserText.label: 'Lote proveedor'
      SupplierBatch,
      @EndUserText.label: 'Fabricación'
      ProductionDate,
      @EndUserText.label: 'Caducidad'
      ExpiryDate,

      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_GR_BATCH_VE'
      @EndUserText.label: 'Dias hasta caducidad'
      virtual DaysToExpiry      : abap.int4,

      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_GR_BATCH_VE'
      @EndUserText.label: 'Criticidad de la caducidad'
      virtual ExpiryCriticality : abap.int1,

      @EndUserText.label: 'Unidades'
      QtyUnits,
      @Consumption.valueHelpDefinition: [{ entity: { name: 'ZI_GRUnitOfMeasure', element: 'UomCode' } }]
      @EndUserText.label: 'Unidad base'
      BaseUnit,
      @EndUserText.label: 'Peso'
      QtyWeight,
      @Consumption.valueHelpDefinition: [{ entity: { name: 'ZI_GRUnitOfMeasure', element: 'UomCode' } }]
      @EndUserText.label: 'Unidad de peso'
      WeightUnit,

      @ObjectModel.text.element: ['BatchStatusText']
      @EndUserText.label: 'Estado'
      BatchStatus,

      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_GR_BATCH_VE'
      @EndUserText.label: 'Estado del lote'
      virtual BatchStatusText        : abap.char( 20 ),

      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_GR_BATCH_VE'
      @EndUserText.label: 'Criticidad del lote'
      virtual BatchStatusCriticality : abap.int1,

      LocalLastChangedAt,

      /* Asociaciones */
      _Item    : redirected to parent ZC_GRItemTP,
      _Receipt : redirected to ZC_GRReceiptTP
}
