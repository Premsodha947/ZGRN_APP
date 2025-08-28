@AbapCatalog.sqlViewName: 'ZMM_CONSUMPTION'
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZMM_CONSUMPTION'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view ZMM_Consumption_Item
  as select from YPO as c


{
  key c.Ponumber as PurchaseOrder, 
  key c.Itemno as PurchaseOrderItem,
  key c.Material,
      c.BaseUnit,
      c.Postedquantity,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'

//div(a.RequiredQuantity, c.Quantity  ) as RequiredQuan,
division( c.RequiredQuantity, c.Quantity , 3 ) as RequiredQuan,
      c.Materialdesc as ProductDescription, 
      c.GateEntryId,
      c.StorageLocation,
      c.PurchaseOrderItemCategory
//      d.Batch



}
