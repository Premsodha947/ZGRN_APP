@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sum for ZMM_Consumption_Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMM_Consumption_Ite_sum 
as select from ZMM_Consumption_Item
{
key PurchaseOrder,
key PurchaseOrderItem,
key Material,
BaseUnit,
@Semantics.quantity.unitOfMeasure: 'BaseUnit'
( RequiredQuan * Postedquantity ) as RequiredQuantity,
ProductDescription,
GateEntryId,
StorageLocation,
PurchaseOrderItemCategory
//Batch    
}


where RequiredQuan * Postedquantity >= 0
