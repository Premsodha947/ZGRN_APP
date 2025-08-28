CLASS zcl_mm_grn_http DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.

    TYPES : BEGIN OF ty,

              DocumentDate   TYPE sy-datum,
              PostingDate    TYPE sy-datum,
              Ponumber       TYPE STRing,
              Itemno         TYPE i_materialdocumentitem_2-MaterialDocumentItem,
              Material       TYPE c LENGTH 18,
              Materialdesc   TYPE STRing,
              StorageLocation TYPE i_materialdocumentitem_2-StorageLocation,
              Quantity       TYPE i_materialdocumentitem_2-QuantityInBaseUnit,
              Postedquantity TYPE i_materialdocumentitem_2-QuantityInBaseUnit,
              MaterialDocument type string,
              GateEntrynO type  string,
              Type type  string,



            END OF ty.

    CLASS-DATA tabdata TYPE TABLE OF ty.

    TYPES : BEGIN OF ty1,

              GateEntryID    TYPE c LENGTH 20,
              InwardType     TYPE string,
              invoiceNo      TYPE string,
              InvoiceDate    TYPE STRING ,
              PONumber       TYPE string,
              Supplier       TYPE string,
              GRGoodReceipt  TYPE string,
              PostingDate    TYPE string,
              TypeOfPosting  TYPE string,
              LRNumber       TYPE STRing,
              LRDate         TYPE string,
              EwayBillNo     TYPE STRing,
              Transporter    TYPE STRing,
              VehicleNo      TYPE STRing,
              Type           TYPE STRing,
              Material       TYPE STRing,
              StoLoc         TYPE string,
              Plant          TYPE i_materialdocumentitem_2-Plant,
              matdoc     TYPE string,
              GateEntryNo  TYPE string,
              MaterialDocumentYear  TYPE string,
              FirstTableData LIKE tabdata,

            END OF ty1.

    CLASS-DATA tab1 TYPE ty1.

    DATA : ty_str TYPE STANDARD  TABLE OF ty.

    TYPES : BEGIN OF atabledata ,
              tabledata LIKE  ty_str,
            END OF atabledata .

    TYPES : BEGIN OF ty_final ,
              headerData TYPE  ty1,
              TableData  LIKE tabdata,
            END OF ty_final .


    DATA it_data TYPE ty_final.

*    DATA validation TYPE zinward_gate_itm .


    INTERFACES if_http_service_extension.




    CLASS-METHODS
      get_mat
        IMPORTING VALUE(mat)      TYPE i_product-Product
        RETURNING VALUE(material) TYPE string.


  PROTECTED SECTION.

  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_MM_GRN_HTTP IMPLEMENTATION.


  METHOD get_mat.
    DATA matnr TYPE c LENGTH 18.

    matnr = |{ material ALPHA = IN }|.
    material = matnr.
  ENDMETHOD.


  METHOD if_http_service_extension~handle_request.
    DATA responce TYPE string.


    " TODO: variable is assigned but never used (ABAP cleaner)
    DATA(req) = request->get_form_fields( ).
    response->set_header_field( i_name  = 'Access-Control-Allow-Origin'
                                i_value = '*' ).
    response->set_header_field( i_name  = 'Access-Control-Allow-Credentials'
                                i_value = 'true' ).
    DATA(body) = request->get_text( ).

    xco_cp_json=>data->from_string( body )->write_to( REF #( it_data ) ).


*if it_data-headerdata-grgoodreceipt = '101'.
*
* DATA(resp) = zcl_541=>update_header( body = body ) .
*
*ENDIF.
""""""""""""""""""""""""""""""""""""""""""""""""""""""""Prem Singh""""""""""""""""""""""""
* DATA GATE TYPE STRING.
*   gate = it_data-headerdata-gateentryid - 1 .
*   DATA error TYPE string .
*
*   DATA: gate_18 TYPE string.
*
*gate_18 = |{ '0000000000' }{ gate }|.
*
*  SELECT FROM zinward_gate_itm as a
*     LEFT OUTER JOIN ZMM_Consumption_Ite_sum as b on ( b~GateEntryId = a~gate_entry_id and
*                               b~PurchaseOrder = a~ponumber and b~PurchaseOrderItem = a~itemno )
*     LEFT OUTER JOIN zinward_gate_hdr as c on ( c~gate_entry_id = a~gate_entry_id )
*    FIELDS
*     a~material,
*     a~ponumber
*     b~PurchaseOrderItem,
*     b~PurchaseOrderItemCategory,
*     c~materialdocno
*   WHERE a~gate_entry_id = @gate_18 INTO TABLE @DATA(it_mat) .
*     READ TABLE it_mat INTO data(wa_mat) INDEX 1 .
*
*     IF wa_mat-PurchaseOrderItemCategory = '3' .
*    IF it_data-headerdata-matdoc <> wa_mat-materialdocno .
*    error = 'Please Reconcile Your Previous document&&&&&' .
*    ENDIF.
*    ENDIF.
*
*    response->set_text( error ).
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""Prem Singh""""""""""""""""""""""""
    DATA json TYPE string.
    IF it_data IS INITIAL.
      RETURN.
    ENDIF.

    DATA : goodsmovement TYPE c LENGTH 3.
      DATA gdsmvtcode TYPE c LENGTH 2..



       DATA: lv_gate_entry_id1 TYPE string,
                lv_materialdocno1 TYPE string,
                lv_MaterialDocumentYear TYPE string,
                lv_status1        TYPE string.

IF it_data-headerdata-type = 'GRNCancel'.

  lv_gate_entry_id1 = it_data-headerdata-GateEntryNo.
  lv_MaterialDocumentYear = it_data-headerdata-MaterialDocumentYear.
  lv_materialdocno1 = ''.
  lv_status1 = '01'.

  UPDATE zinward_gate_hdr
  SET materialdocno = @lv_materialdocno1,
      status        = @lv_status1
  WHERE gate_entry_id = @lv_gate_entry_id1
    AND fiscalyear    = @lv_MaterialDocumentYear
    AND status        = '02'.

  IF sy-subrc = 0.
    COMMIT WORK.
  ELSE.
*    MESSAGE 'Update failed' TYPE 'E'.
  ENDIF.

ENDIF.


LOOP AT it_data-tabledata into data(wa).

if wa-type = 'Update'.
          lv_gate_entry_id1 =     it_data-headerdata-gateentryid.
          lv_materialdocno1 = wa-materialdocument.
          lv_status1 = '02'.


          UPDATE zinward_gate_hdr
            SET MaterialDocNo = @lv_materialdocno1,
                status  = @lv_status1
            WHERE gate_entry_id = @lv_gate_entry_id1.

ENDIF.
ENDLOOP.
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
DATA : lv_date_dats TYPE d.

lv_date_dats = |{ it_data-headerdata-invoicedate+6(4) }{ it_data-headerdata-invoicedate+3(2) }{ it_data-headerdata-invoicedate+0(2) }|.

"""""""""""""""""""""""""""""""""""""""
   SELECT SINGLE * FROM ZGATE_HEADER_CDS WHERE asn = @it_data-headerdata-gateentryid
    INTO @DATA(CUSTOMFIELD).


      DATA matnr TYPE c LENGTH 18.
*      DATA item TYPE c LENGTH 4.
*



if it_data-headerdata-grgoodreceipt = '101'.

   MODIFY ENTITIES OF i_materialdocumenttp
           ENTITY materialdocument
           CREATE FROM VALUE #( ( %cid                       = 'My%CID_1'
                                  goodsmovementcode          = '01'
                                  postingdate                = sy-datum   " RESPO-postingdate    " sy-datum
                                  documentdate               = lv_date_dats  " respo-docdate " sy-datum
                                  MaterialDocumentHeaderText = it_data-headerdata-gateentryid  "'  ' " Respo-challan
                                  ReferenceDocument          = it_data-headerdata-invoiceno
                                  %control-goodsmovementcode = cl_abap_behv=>flag_changed
                                  %control-postingdate       = cl_abap_behv=>flag_changed
                                  %control-documentdate      = cl_abap_behv=>flag_changed ) )

           ENTITY materialdocument
           CREATE BY \_materialdocumentitem
           FROM VALUE #(
               ( %cid_ref = 'My%CID_1'
                 %target  = VALUE #(
                     FOR any IN it_data-tabledata  INDEX INTO i


                     ( %cid                      = |My%CID_{ i }_001|
                       material                  =   any-material                   ""get_mat( mat = conv #( any-material ) )
                       plant                     =  it_data-headerdata-plant
                       storagelocation           =  any-storagelocation
                       goodsmovementtype         = '101'
*                       Batch                     =  '0000000028'
                       InventorySpecialStockType = ' ' " 'E'
                       Supplier                  = '' "|{ it_data-headerdata-supplier ALPHA = IN }|  " '0001100157'
                       Customer                  = ' '
                       quantityinentryunit       = any-postedquantity " '20'
                       entryunit                 = ' '
                       PurchaseOrder             = |{ any-ponumber ALPHA = IN }| " '1430000052'
                       PurchaseOrderItem         =  |{ any-itemno ALPHA = IN }| "  '00010'
                       goodsmovementrefdoctype   = 'B'
*                       materialdocumentitemtext  = tab1-docheadtext
*                        goodsmovementrefdoctype   = goodsmovementrefdoctype
*                         Batch                    =  '0000000028'
                        yy1_lr_no1_mmi            = CUSTOMFIELD-Lrnumber
                        YY1_VehicleNo1_MMI        = CUSTOMFIELD-Vehicleno
                        yy1_lr_date1_mmi          = CUSTOMFIELD-Lrdate
                        YY1_E_WAYBILLNo_MMI       = CUSTOMFIELD-Ewayno
*                        YY1_E_WAYBILLDate1_MMI    = CUSTOMFIELD-InvoiceDate
                        YY1_Transporter_Name_MMI  = CUSTOMFIELD-Transporter
                        YY1_DeliveryChallanNo_MMI = CUSTOMFIELD-Zchalan
                       IsCompletelyDelivered     = ' '
                       ) ) ) )
           MAPPED   DATA(ls_create_mapped)
           FAILED   DATA(ls_create_failed)
           REPORTED DATA(ls_create_reported).
    COMMIT ENTITIES BEGIN
           RESPONSE OF i_materialdocumenttp
           FAILED DATA(commit_failed)
           REPORTED DATA(commit_reported).

    IF commit_failed-materialdocument IS NOT INITIAL.

      LOOP AT commit_reported-materialdocumentitem ASSIGNING FIELD-SYMBOL(<data>).
        DATA(mszty) = sy-msgty.
        DATA(msz_1) = | { sy-msgv1 } { sy-msgv2 }  { sy-msgv3 } { sy-msgv4 } Message Type- { sy-msgid } Message No { sy-msgno }  |.
      ENDLOOP.
      IF commit_failed-materialdocument IS INITIAL.
        CLEAR mszty.
      ENDIF.
    ELSE.
      LOOP AT ls_create_mapped-materialdocument ASSIGNING FIELD-SYMBOL(<keys_header>).
        IF mszty = 'E' OR mszty = 'W'.
          EXIT.
        ENDIF.
        CONVERT KEY OF i_materialdocumenttp
                FROM <keys_header>-%pid
                TO <keys_header>-%key.

                  """""""""""""""""""""""""""""Material doc. update in header table """"""""""""""""""""""""""""""""""""""""

          DATA: lv_gate_entry_id TYPE string,
                lv_materialdocno TYPE string,
                lv_status        TYPE string.

          lv_gate_entry_id =     it_data-headerdata-gateentryid.
          lv_materialdocno = <keys_header>-MaterialDocument.
          lv_status = '02'.


          UPDATE zinward_gate_hdr
            SET MaterialDocNo = @lv_materialdocno,
                status  = @lv_status
            WHERE gate_entry_id = @lv_gate_entry_id.





          """"""""""""""""""""""""""""""""""""""



      ENDLOOP.

      LOOP AT ls_create_mapped-materialdocumentitem ASSIGNING FIELD-SYMBOL(<keys_item>).
        IF mszty = 'E' OR mszty = 'W'.
          EXIT.
        ENDIF.
        CONVERT KEY OF i_materialdocumentitemtp
                FROM <keys_item>-%pid
                TO <keys_item>-%key.
      ENDLOOP.
    ENDIF.
    COMMIT ENTITIES END.
    DATA result TYPE string.
    IF mszty = 'E' OR mszty = 'W'.
      result = |ERROR { msz_1 } |.
    ELSE.

      IF <keys_header> IS ASSIGNED.

        DATA(grn) = <keys_header>-MaterialDocument.
        " data result type string .
        DATA result1 TYPE string.
        result = <keys_header>-MaterialDocument.
        result1 = <keys_header>-MaterialDocumentYear.
      ENDIF.
    ENDIF.

    IF mszty = 'E' OR mszty = 'W' OR grn IS INITIAL  .
      json = |ERROR { msz_1 } | .
    ELSE.
      CONCATENATE 'Material Document' result  'Created Suscessfully' INTO json SEPARATED BY ' '.
    ENDIF.
    response->set_text( json  ).

 else.
 DATA material_bapi  TYPE c LENGTH 18.
* LOOP AT it_data-tabledata ASSIGNING FIELD-SYMBOL(<wa>).
 DATA Supplier TYPE c LENGTH 10.

Supplier = |{ it_data-headerdata-supplier ALPHA = IN }| .

* material_bapi = |{ <wa>-material  ALPHA = IN }|.
MODIFY ENTITIES OF i_materialdocumenttp
           ENTITY materialdocument
           CREATE FROM VALUE #( ( %cid                       = 'My%CID_1'
                                  goodsmovementcode          = '04'
                                  postingdate                = sy-datum   " RESPO-postingdate    " sy-datum
                                  documentdate               = lv_date_dats  " respo-docdate " sy-datum
                                  MaterialDocumentHeaderText = it_data-headerdata-gateentryid
                                  ReferenceDocument          = it_data-headerdata-invoiceno
                                  %control-goodsmovementcode = cl_abap_behv=>flag_changed
                                  %control-postingdate       = cl_abap_behv=>flag_changed
                                  %control-documentdate      = cl_abap_behv=>flag_changed
                                  %control-ReferenceDocument      = cl_abap_behv=>flag_changed
                                  %control-MaterialDocumentHeaderText      = cl_abap_behv=>flag_changed ) )


            ENTITY materialdocument
           CREATE BY \_materialdocumentitem
           FROM VALUE #(
               ( %cid_ref = 'My%CID_1'
                 %target  = VALUE #(
                     FOR any1 IN it_data-tabledata  INDEX INTO i



                     ( %cid                      = |My%CID_{ i }_001|
                       material                  =  any1-material                                       ""get_mat( mat = conv #( any1-material ) )
*                       MaterialDocumentItem      =  any1-itemno
                       plant                     = it_data-headerdata-plant
                       storagelocation           = any1-storagelocation
                       goodsmovementtype         = '542'
*                       InventorySpecialStockType = ' ' " 'E'
                       Supplier                  =  Supplier " '0001100157'
*                       Customer                  = ' '
                       quantityinentryunit       =  any1-quantity " '20'
                       entryunit                 = ''
                       PurchaseOrder             = ' ' " '1430000052'
                       PurchaseOrderItem         = ' '    " '00010'
                       goodsmovementrefdoctype   = ' '

*                       materialdocumentitemtext  = tab1-docheadtext
*                        goodsmovementrefdoctype   = goodsmovementrefdoctype
                        yy1_lr_no1_mmi            = CUSTOMFIELD-Lrnumber
                        YY1_VehicleNo1_MMI        = CUSTOMFIELD-Vehicleno
                        yy1_lr_date1_mmi          = CUSTOMFIELD-Lrdate
                        YY1_E_WAYBILLNo_MMI       = CUSTOMFIELD-Ewayno
*                        YY1_E_WAYBILLDate1_MMI    = CUSTOMFIELD-InvoiceDate
                        YY1_Transporter_Name_MMI  = CUSTOMFIELD-Transporter
                        YY1_DeliveryChallanNo_MMI = CUSTOMFIELD-Zchalan
                       IsCompletelyDelivered     = ' '


                         %control-plant                 = cl_abap_behv=>flag_changed
                         %control-material              = cl_abap_behv=>flag_changed
                         %control-GoodsMovementType     = cl_abap_behv=>flag_changed
                         %control-storagelocation       = cl_abap_behv=>flag_changed
                         %control-QuantityInEntryUnit   = cl_abap_behv=>flag_changed
                         %control-entryunit             = cl_abap_behv=>flag_changed
                         %control-Supplier             = cl_abap_behv=>flag_changed
                         %control-PurchaseOrder             = cl_abap_behv=>flag_changed
                         %control-PurchaseOrderItem             = cl_abap_behv=>flag_changed
                         %control-goodsmovementrefdoctype             = cl_abap_behv=>flag_changed
                         %control-IsCompletelyDelivered             = cl_abap_behv=>flag_changed

                       ) ) ) )
           MAPPED   ls_create_mapped
           FAILED   ls_create_failed
           REPORTED ls_create_reported.
    COMMIT ENTITIES BEGIN
           RESPONSE OF i_materialdocumenttp
           FAILED commit_failed
           REPORTED commit_reported.

    IF commit_failed-materialdocument IS NOT INITIAL.

      LOOP AT commit_reported-materialdocumentitem ASSIGNING FIELD-SYMBOL(<data1>).
          mszty = sy-msgty.
         msz_1 = | { sy-msgv1 } { sy-msgv2 } { sy-msgv3 } { sy-msgv4 } Message Type- { sy-msgid } Message No { sy-msgno } |.
      ENDLOOP.
      IF commit_failed-materialdocument IS INITIAL.
        CLEAR mszty.
      ENDIF.
    ELSE.
      LOOP AT ls_create_mapped-materialdocument ASSIGNING FIELD-SYMBOL(<keys_header1>).
        IF mszty = 'E' OR mszty = 'W'.
          EXIT.
        ENDIF.
        CONVERT KEY OF i_materialdocumenttp
                FROM <keys_header1>-%pid
                TO <keys_header1>-%key.

****************************************************************************************
          lv_gate_entry_id =     it_data-headerdata-gateentryid.
          lv_materialdocno = <keys_header1>-MaterialDocument.
          lv_status = '02'.


          UPDATE zinward_gate_hdr
            SET MaterialDocNo = @lv_materialdocno,
                status  = @lv_status
            WHERE gate_entry_id = @lv_gate_entry_id.

********************************************************************************


      ENDLOOP.

      LOOP AT ls_create_mapped-materialdocumentitem ASSIGNING FIELD-SYMBOL(<keys_item1>).
        IF mszty = 'E' OR mszty = 'W'.
          EXIT.
        ENDIF.
        CONVERT KEY OF i_materialdocumentitemtp
                FROM <keys_item1>-%pid
                TO <keys_item1>-%key.
      ENDLOOP.
    ENDIF.
    COMMIT ENTITIES END.

* ENDLOOP.
*    DATA result TYPE string.
    IF mszty = 'E' OR mszty = 'W'.
      result = |ERROR { msz_1 } |.
    ELSE.

      IF <keys_header1> IS ASSIGNED.

        grn = <keys_header1>-MaterialDocument.
        " data result type string .
*        DATA result1 TYPE string.
        result = <keys_header1>-MaterialDocument.
        result1 = <keys_header1>-MaterialDocumentYear.
      ENDIF.
    ENDIF.



    IF mszty = 'E' OR mszty = 'W' OR grn IS INITIAL.
      json = |ERROR { msz_1 } |.
    ELSE.
      CONCATENATE 'Material Document' result 'Created Suscessfully' INTO json SEPARATED BY ' '.
    ENDIF.
    response->set_text( json ).

 ENDIF.
  ENDMETHOD.
ENDCLASS.
