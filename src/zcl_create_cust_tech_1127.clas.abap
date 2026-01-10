CLASS zcl_create_cust_tech_1127 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.

CLASS zcl_create_cust_tech_1127 IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    TRY.

        DATA: lt_customer    TYPE STANDARD TABLE OF zta_custome_1127,
              lt_technicians TYPE STANDARD TABLE OF zta_technic_1127,
              lt_status      TYPE STANDARD TABLE OF zta_status_1127,
              lt_priorities  TYPE STANDARD TABLE OF zta_priorit_1127,
              lv_message     TYPE string.


        " Populate Customers
        lt_customer = VALUE #( ( customer_id = '30000001' name = 'Alice Johnson'  address = '123 Maple St, Berlin' phone = '+49 30 1234567' )
                               ( customer_id = '30000002' name = 'Markus Schmidt' address = '45 Lindenweg, Munich' phone = '+49 89 2345678' ) ).

        " Populate Technicians
        lt_technicians = VALUE #( ( technician_id = '50000001' name = 'Daniel Weber' specialty = 'IT SUPPORT' )
                                  ( technician_id = '50000002' name = 'Priya Nair' specialty = 'AUTOMATION' ) ).

        " Populate Status
        lt_status = VALUE #( ( status_code = 'PE' status_description = 'PENDING' )
                             ( status_code = 'C0' status_description = 'COMPLETED' ) ).

        " Populate Priority
        lt_priorities = VALUE #( ( priority_code = 'A' priority_description = 'High' )
                                 ( priority_code = 'B' priority_description = 'Low' ) ).

        MODIFY zta_custome_1127 FROM TABLE @lt_customer.

        IF sy-subrc EQ 0.
          lv_message = |Customers Inserted/Modified: { sy-dbcnt }|.
          out->write( lv_message ).
        ENDIF.

        MODIFY zta_technic_1127 FROM TABLE @lt_technicians.

        IF sy-subrc EQ 0.
          lv_message = |Technicians Inserted/Modified: { sy-dbcnt }|.
          out->write( lv_message ).
        ENDIF.

        MODIFY zta_status_1127 FROM TABLE @lt_status.

        IF sy-subrc EQ 0.
          lv_message = |Status Inserted/Modified: { sy-dbcnt }|.
          out->write( lv_message ).
        ENDIF.

        MODIFY zta_priorit_1127 FROM TABLE @lt_priorities.

        IF sy-subrc EQ 0.
          lv_message = |Priorities Inserted/Modified: { sy-dbcnt }|.
          out->write( lv_message ).
        ENDIF.

      CATCH cx_root INTO DATA(lx_excep).
        out->write( lx_excep->get_text(  ) ).
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
