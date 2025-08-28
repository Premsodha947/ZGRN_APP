@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS FOR NORMAL PO'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity YPO 
as select from zinward_gate_itm as a
left outer join ZGATE_HEADER_CDS as b on ( b.asn = a.gate_entry_id )
left outer join I_PurchaseOrderItemAPI01 as a1 on ( a1.PurchaseOrder = a.ponumber  and a1.PurchaseOrderItem = a.itemno and a1.Material = a.material )
left outer join I_ProductStorageLocationBasic as b1 on (  b1.Product = a1.Material and b1.Plant = a1.Plant and b1.StorageLocation = a1.StorageLocation )                                              
left outer join I_Product as d on ( d.Product = a.material)  
left outer join I_POSubcontractingCompAPI01 as e on ( e.PurchaseOrder = a.ponumber and e.PurchaseOrderItem = a.itemno) 
{
 key a.gate_entry_id as GateEntryId,
 a.ponumber as Ponumber,
 a.itemno as Itemno,
 a.material as Material,
 a.materialdesc as Materialdesc,
 a.quantity as Quantity,
 a.postedquantity as Postedquantity,
 b.Inwardtype,
 d.BaseUnit,
 b1.StorageLocation,
//a1.PurchaseOrderItemCategory,
@Semantics.quantity.unitOfMeasure: 'BaseUnit'
e.RequiredQuantity,
e.DebitCreditCode,
a1.PurchaseOrderItemCategory





}
where a1.PurchaseOrderItemCategory != '3'   and a.ponumber like '45%'
and b.Inwardtype = 'RECPO' and e.DebitCreditCode  <> 'S'                 
                  
union

select from zinward_gate_itm as a
left outer join ZGATE_HEADER_CDS as b on ( b.asn = a.gate_entry_id )
left outer join I_PurchaseOrderItemAPI01 as a1 on ( a1.PurchaseOrder = a.ponumber  and a1.PurchaseOrderItem = a.itemno and a1.Material = a.material )
left outer join I_ProductStorageLocationBasic as b1 on (  b1.Product = a1.Material and b1.Plant = a1.Plant and b1.StorageLocation = a1.StorageLocation )                                              
left outer join I_POSubcontractingCompAPI01 as e on ( e.PurchaseOrder = a.ponumber and e.PurchaseOrderItem = a.itemno) 
left outer join I_Product as d on ( d.Product = e.Material)  
left outer join I_ProductDescription as D1 on ( D1.Product = e.Material ) 

{
 key a.gate_entry_id as GateEntryId,
 a.ponumber as Ponumber,
 a.itemno as Itemno,
 e.Material as Material,
 D1.ProductDescription as Materialdesc,
 a.quantity as Quantity,
 a.postedquantity as Postedquantity,
 b.Inwardtype,
 d.BaseUnit,
 b1.StorageLocation,
//a1.PurchaseOrderItemCategory,
//@Semantics.quantity.unitOfMeasure: 'BaseUnit'
e.RequiredQuantity,
e.DebitCreditCode,
a1.PurchaseOrderItemCategory
//
//
//
//
//
}
where a1.PurchaseOrderItemCategory = '3'   and a.ponumber like '46%'
and b.Inwardtype = 'RECPO'   and e.DebitCreditCode  <> 'S'
                  
// union
// 
// select from zinward_gate_itm as a
//left outer join ZGATE_HEADER_CDS as b on ( b.asn = a.gate_entry_id )
//left outer join I_PurchaseOrderItemAPI01 as a1 on ( a1.PurchaseOrder = a.ponumber  and a1.PurchaseOrderItem = a.itemno and a1.Material = a.material )
//left outer join I_ProductStorageLocationBasic as b1 on (  b1.Product = a1.Material and b1.Plant = a1.Plant and b1.StorageLocation = a1.StorageLocation )  
//left outer join I_SchedgAgrmtItmApi01 as c on ( c.SchedulingAgreement = a.ponumber and c.SchedulingAgreementItem =  a.itemno 
//                                                 and c.Material = a.material   ) 
//left outer join I_POSubcontractingCompAPI01 as e on ( e.PurchaseOrder = c.SchedulingAgreement and e.PurchaseOrderItem = c.SchedulingAgreementItem) 
//left outer join I_ProductPlantBasic as c_sub on ( c_sub.Product = c.Material and c_sub.Plant = c.Plant )   
//left outer join I_Product as d on ( d.Product = c_sub.Product)  
//left outer join I_ProductDescription as D1 on ( D1.Product = e.Material ) 
//{
//
// key a.gate_entry_id as GateEntryId,
// c.SchedulingAgreement as Ponumber,
// c.SchedulingAgreementItem as Itemno,
// c_sub.Product as Material,
// D1.ProductDescription as Materialdesc,
// a.quantity as Quantity,
// a.postedquantity as Postedquantity,
// b.Inwardtype,
// d.BaseUnit,
// b1.StorageLocation,
////a1.PurchaseOrderItemCategory,
////@Semantics.quantity.unitOfMeasure: 'BaseUnit'
////e.RequiredQuantity,
// substring(cast(c_sub.SpecialProcurementType as abap.char(2)), 1, 1) as PurchaseOrderItemCategory
//
//
//}
//
//where c_sub.SpecialProcurementType != '30'   and a.ponumber like '55%'
//and b.Inwardtype = 'RECPO'   



//select from I_MaterialBOMLink as a
//left outer join I_BillOfMaterialItemBasic as b on ( b.BillOfMaterial = a.BillOfMaterial 
//                                          and a.BillOfMaterialCategory = 'M' and a.BillOfMaterialVariantUsage = '1')
//left outer join I_BillOfMaterialHeaderDEX_2 as c on ( c.BillOfMaterial = a.BillOfMaterial )  
//left outer join I_ProductDescription as D on ( D.Product = b.BillOfMaterialComponent )                                         
//
//{  
//key a.Material as compo_material,
//key a.BillOfMaterial,
//key a.Plant,  
//b.BillOfMaterialComponent,
//b.BillOfMaterialItemNumber,
//b.BillOfMaterialItemUnit,
//@Semantics.quantity.unitOfMeasure: 'BillOfMaterialItemUnit'
//b.BillOfMaterialItemQuantity,
//c.BOMHeaderBaseUnit,
//@Semantics.quantity.unitOfMeasure: 'BOMHeaderBaseUnit'
//c.BOMHeaderQuantityInBaseUnit ,
////division( c.BOMHeaderQuantityInBaseUnit, b.BillOfMaterialItemQuantity, 2) as requirendqty
////c.BOMHeaderQuantityInBaseUnit /  b.BillOfMaterialItemQuantity as requirendqty
//cast(c.BOMHeaderQuantityInBaseUnit as abap.dec(15,3)) / 
//cast(b.BillOfMaterialItemQuantity as abap.dec(15,3)) as requirendqty,
//D.ProductDescription
//}

              
