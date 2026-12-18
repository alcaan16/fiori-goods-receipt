@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Entrada de mercancia - Proyeccion'
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZC_GRReceiptTP
  provider contract transactional_query
  as projection on ZR_GRReceiptTP
{
  key ReceiptUuid,

      @Search.defaultSearchElement: true
      @EndUserText.label: 'Nº entrada'
      ReceiptNumber,

      @Consumption.valueHelpDefinition: [{ entity: { name: 'ZI_GRSupplier', element: 'SupplierId' } }]
      @ObjectModel.text.element: ['SupplierName']
      @EndUserText.label: 'Proveedor'
      SupplierId,
      _Supplier.SupplierName as SupplierName,

      @Search.defaultSearchElement: true
      @EndUserText.label: 'Albarán'
      DeliveryNote,

      @EndUserText.label: 'Fecha de recepción'
      ReceiptDate,
      @EndUserText.label: 'Centro'
      PlantId,

      @ObjectModel.text.element: ['OverallStatusText']
      @EndUserText.label: 'Estado'
      OverallStatus,

      // Texto y color del estado para Fiori. Elementos virtuales porque una
      // projection view no admite expresiones case, y calcularlos en la vista R
      // obligaria a llevarlos tambien a la tabla de draft.
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_GR_RECEIPT_VE'
      @EndUserText.label: 'Estado'
      virtual OverallStatusText        : abap.char( 20 ),

      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_GR_RECEIPT_VE'
      @EndUserText.label: 'Criticidad del estado'
      virtual OverallStatusCriticality : abap.int1,

      @EndUserText.label: 'Total unidades'
      TotalQuantity,
      @Consumption.valueHelpDefinition: [{ entity: { name: 'ZI_GRUnitOfMeasure', element: 'UomCode' } }]
      @EndUserText.label: 'Unidad base'
      TotalUnit,
      @EndUserText.label: 'Peso total'
      TotalWeight,
      @Consumption.valueHelpDefinition: [{ entity: { name: 'ZI_GRUnitOfMeasure', element: 'UomCode' } }]
      @EndUserText.label: 'Unidad de peso'
      WeightUnit,

      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_GR_RECEIPT_VE'
      @EndUserText.label: 'Peso medio por pieza'
      virtual WeightPerPiece           : abap.dec( 13, 3 ),

      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      LocalLastChangedAt,

      /* Asociaciones */
      _Item : redirected to composition child ZC_GRItemTP,
      _Supplier
}
