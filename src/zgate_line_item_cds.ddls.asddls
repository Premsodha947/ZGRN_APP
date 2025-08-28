@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS FOR LINE ITEM DETAILS'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

define view entity ZGATE_LINE_ITEM_CDS 
as select from zinward_gate_itm as a
left outer join ZGATE_HEADER_CDS as b on ( b.asn = a.gate_entry_id )
left outer join I_PurchaseOrderItemAPI01 as a1 on ( a1.PurchaseOrder = a.ponumber  and a1.PurchaseOrderItem = a.itemno and a1.Material = a.material )
left outer join I_ProductStorageLocationBasic as b1 on (  b1.Product = a1.Material and b1.Plant = a1.Plant and b1.StorageLocation = a1.StorageLocation )  
left outer join I_SchedgAgrmtItmApi01 as c on ( c.SchedulingAgreement = a.ponumber and c.SchedulingAgreementItem =  a.itemno 
                                                 and c.Material = a.material   ) 
left outer join I_Product as d on ( d.Product = a.material)  
//left outer join I_POSubcontractingCompAPI01 as e on ( e.PurchaseOrder = a.ponumber and e.PurchaseOrderItem = a.itemno) 
left outer join I_ProductPlantBasic as c_sub on ( c_sub.Product = c.Material and c_sub.Plant = c.Plant )
                                             

                                                 
{
 key a.gate_entry_id as GateEntryId,
// a.ponumber as Ponumber,
case 
    when a.ponumber is null or a.ponumber = '' then c.SchedulingAgreement
    else a.ponumber
end as Ponumber,
 a.itemno as Itemno,
 a.material as Material,
 a.materialdesc as Materialdesc,
 a.quantity as Quantity,
 a.postedquantity as Postedquantity,
 b.Inwardtype,
 d.BaseUnit,
 case 
       when  b1.StorageLocation is null or b1.StorageLocation = '' then c.StorageLocation
    else b1.StorageLocation 
  end as StorageLocation,
//a1.PurchaseOrderItemCategory,
//@Semantics.quantity.unitOfMeasure: 'BaseUnit'
//e.RequiredQuantity,
//c.Plant,
b.Plant,
case 
    when a1.PurchaseOrderItemCategory is null or a1.PurchaseOrderItemCategory = '' 
        then substring(cast(c_sub.SpecialProcurementType as abap.char(2)), 1, 1)
    else a1.PurchaseOrderItemCategory 
end as PurchaseOrderItemCategory

    
}
