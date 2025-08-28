@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS FOR HEADER DETAILS'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZGATE_HEADER_CDS 
as select from zinward_gate_hdr as a 
left outer join I_PurchaseOrderAPI01 as b on ( b.PurchaseOrder = a.ponumber)
left outer join  I_Supplier as c on ( c.Supplier = b.Supplier  )
left outer join I_SchedgagrmthdrApi01 as d on ( d.SchedulingAgreement = a.ponumber  )
left outer join  I_Supplier as d1 on ( d1.Supplier = d.Supplier  )
left outer join  I_Supplier as d2 on ( d2.Supplier = a.vendor  )

{
key a.gate_entry_id as asn,
a.invoice_no as InvoiceNo,
a.plant as Plant,
a.inwardtype as Inwardtype,
a.fiscalyear as Fiscalyear,
a.system_date as SystemDate,
a.system_time as SystemTime,
a.invoice_date as InvoiceDate,
a.lrdate as Lrdate,
a.lrnumber as Lrnumber,
a.ponumber as Ponumber,
a.ewayno as Ewayno,
a.amount as Amount,
a.vehicleno as Vehicleno,
a.transporter as Transporter,
a.zchalan as Zchalan,
//a.vendor as Vendor,
case 
  when a.vendor = '' then 
    case 
      when c.Supplier = '' then d.SchedulingAgreement
      else c.Supplier
    end
  else a.vendor
end as Vendor,

//case 
//  when a.vendor = '' then 
//    case 
//      when c.SupplierName = '' then d.SchedulingAgreement
//      else d1.SupplierName
//    end
//  else c.SupplierName
//end as VendorName,

//case 
//  when a.vendor = '' then d1.SupplierName
//  else c.SupplierName
//end as VendorName,

//case 
//  when a.vendor = '' then 
//    case 
//      when d1.SupplierName = '' then d2.SupplierName
//      else c.SupplierName
//    end
//  else 
//    case 
//      when c.SupplierName = '' then d2.SupplierName
//      else d2.SupplierName
//    end
//end as VendorName,

case 
  when a.vendor = '' then 
    case 
      when d1.SupplierName = '' then 
        case 
          when c.SupplierName = '' and d2.SupplierName = '' then d1.SupplierName
          else d2.SupplierName
        end
      else c.SupplierName
    end
  else 
    case 
      when c.SupplierName = '' then 
        case 
          when c.SupplierName = '' and d2.SupplierName = '' then d1.SupplierName
          else d2.SupplierName
        end
      else d2.SupplierName
    end
end as VendorName,






a.materialdocno as Materialdocno,
a.qrcode as Qrcode,
a.status as Status    
}
