@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cds for Subcomponent'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zsub_component 
as select from I_MaterialBOMLink as a
left outer join I_BillOfMaterialItemDEX_2 as b on ( b.BillOfMaterial = a.BillOfMaterial 
           and b.BillOfMaterialCategory = a.BillOfMaterialCategory and b.BillOfMaterialVariant = a.BillOfMaterialVariant )
//           and a.BillOfMaterialCategory = 'M' and a.BillOfMaterialVariant = '01'  )
left outer join I_BillOfMaterialHeaderDEX_2 as c on ( c.BillOfMaterial = a.BillOfMaterial 
                    and c.BillOfMaterialCategory = a.BillOfMaterialCategory and c.BillOfMaterialVariant = a.BillOfMaterialVariant )  
left outer join I_ProductDescription as D on ( D.Product = b.BillOfMaterialComponent )                                         

{  
key a.Material as compo_material,
key a.BillOfMaterial,
key a.Plant,  
b.BillOfMaterialComponent,
b.BillOfMaterialItemNumber,
b.BillOfMaterialItemUnit,
@Semantics.quantity.unitOfMeasure: 'BillOfMaterialItemUnit'
b.BillOfMaterialItemQuantity,
c.BOMHeaderBaseUnit,
@Semantics.quantity.unitOfMeasure: 'BOMHeaderBaseUnit'
c.BOMHeaderQuantityInBaseUnit ,
//division( c.BOMHeaderQuantityInBaseUnit, b.BillOfMaterialItemQuantity, 2) as requirendqty
//c.BOMHeaderQuantityInBaseUnit /  b.BillOfMaterialItemQuantity as requirendqty
cast(b.BillOfMaterialItemQuantity as abap.dec(15,3)) / 
cast(c.BOMHeaderQuantityInBaseUnit as abap.dec(15,3)) as requirendqty,
D.ProductDescription
}
where a.BillOfMaterialCategory = 'M' and a.BillOfMaterialVariant = '01'
