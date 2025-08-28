@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'for multiplication'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zsub_component_1
 as select from ZGATE_LINE_ITEM_CDS as a
 left outer join zsub_component as b on ( b.compo_material = a.Material and b.Plant = a.Plant  )
{

key a.Ponumber,
key a.Itemno,
//   b.compo_material,
//   b.BillOfMaterial,
   b.Plant,
b.BillOfMaterialComponent,
//b.BillOfMaterialItemNumber,
b.BillOfMaterialItemUnit as BaseUnit,
//BillOfMaterialItemQuantity,
b.BOMHeaderBaseUnit,
//BOMHeaderQuantityInBaseUnit,
@Semantics.quantity.unitOfMeasure: 'BaseUnit'
cast(b.requirendqty * a.Postedquantity as abap.dec( 13, 3 ) ) as RequiredQuantity ,
b.ProductDescription,
a.GateEntryId,
a.StorageLocation
//a.BaseUnit  
}

where b.requirendqty * a.Postedquantity >= 0
