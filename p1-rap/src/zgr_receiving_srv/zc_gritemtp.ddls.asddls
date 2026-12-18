@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Posicion de entrada - Proyeccion'
@Metadata.allowExtensions: true
define view entity ZC_GRItemTP
  as projection on ZR_GRItemTP
{
  key ItemUuid,

      ReceiptUuid,
      @EndUserText.label: 'Posición'
      ItemNumber,

      @Consumption.valueHelpDefinition: [{ entity: { name: 'ZI_GRMaterial', element: 'MaterialId' } }]
      @ObjectModel.text.element: ['MaterialName']
      @EndUserText.label: 'Material'
      MaterialId,
      _Material.MaterialName     as MaterialName,

      // Rango admisible de peso por pieza del material. Lo usa la columna
      // kg/pieza de la app Fiori para avisar antes de guardar.
      _Material.WeightPerUnitMin as WeightPerUnitMin,
      _Material.WeightPerUnitMax as WeightPerUnitMax,

      @EndUserText.label: 'Unidades albarán'
      QtyExpected,
      @EndUserText.label: 'Peso albarán'
      WeightExpected,
      @EndUserText.label: 'Unidades recibidas'
      QtyReceived,
      @EndUserText.label: 'Peso recibido'
      WeightReceived,

      @Consumption.valueHelpDefinition: [{ entity: { name: 'ZI_GRUnitOfMeasure', element: 'UomCode' } }]
      @EndUserText.label: 'Unidad base'
      BaseUnit,
      @Consumption.valueHelpDefinition: [{ entity: { name: 'ZI_GRUnitOfMeasure', element: 'UomCode' } }]
      @EndUserText.label: 'Unidad de peso'
      WeightUnit,

      @EndUserText.label: 'Desviación unidades'
      QtyDeviation,
      @EndUserText.label: 'Desviación peso'
      WeightDeviation,
      @EndUserText.label: 'Desviación %'
      DeviationPct,

      @Consumption.valueHelpDefinition: [{ entity: { name: 'ZI_GRDeviationReason', element: 'ReasonId' } }]
      @ObjectModel.text.element: ['DeviationReasonText']
      @EndUserText.label: 'Motivo'
      DeviationReason,
      _DeviationReason.Description as DeviationReasonText,
      @EndUserText.label: 'Observación'
      DeviationNote,

      @ObjectModel.text.element: ['ItemStatusText']
      @EndUserText.label: 'Estado'
      ItemStatus,

      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_GR_ITEM_VE'
      @EndUserText.label: 'Estado de la posicion'
      virtual ItemStatusText        : abap.char( 20 ),

      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_GR_ITEM_VE'
      @EndUserText.label: 'Criticidad de la posicion'
      virtual ItemStatusCriticality : abap.int1,

      LocalLastChangedAt,

      /* Asociaciones */
      _Receipt : redirected to parent ZC_GRReceiptTP,
      _Batch   : redirected to composition child ZC_GRBatchTP,
      _Material,
      _DeviationReason
}
