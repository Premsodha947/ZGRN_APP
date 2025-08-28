@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'F4 For Storage Location'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZStorageLocation 
as select distinct from 
 I_ProductStorageLocationBasic as b 
{
//key a.PurchaseOrder,
key b.Product , 
key b.StorageLocation    
}
group by
// a.PurchaseOrder,
 b.Product , 
 b.StorageLocation    
