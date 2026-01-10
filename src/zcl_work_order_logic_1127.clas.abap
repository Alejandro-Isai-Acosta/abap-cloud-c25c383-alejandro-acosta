CLASS zcl_work_order_logic_1127 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES:
      if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.

CLASS zcl_work_order_logic_1127 IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    " *********************************************************
    " * Main Class which will simulate the Work Order Process *
    " *********************************************************
    DATA: lv_process_type  TYPE c,
          lv_customer_id   TYPE string VALUE '30000002',
          lv_technician_id TYPE string VALUE '50000002',
          lv_priority      TYPE string VALUE 'A',
          lv_work_order_id TYPE string VALUE '7000000004',
          lv_status        TYPE string VALUE 'PE',
          lv_valid         TYPE abap_bool,
          ls_work_order    TYPE zta_work_or_1127,
          lv_message       TYPE string.

    " In debugging mode we will simulate the process type as follows
    " 1 -> Create Work Order
    " 2 -> Update Work Order
    " 3 -> Delete Work Order
    TRY.

        DATA(lv_user) = sy-uname.

        CASE lv_process_type.
          WHEN 1.
            "*********** CREATE WORK ORDER **************************
            lv_valid = zcl_work_order_validator_1127=>get_instance( )->validate_create_order(
                                                                                  iv_customer_id   = lv_customer_id
                                                                                  iv_technician_id = lv_technician_id
                                                                                  iv_priority      = lv_priority ).

            IF lv_valid EQ abap_true.

              " Validate if the user has access to create the Work Order
              AUTHORITY-CHECK OBJECT 'ZAO_U_1127'
                ID 'ZAF_U_1127' FIELD lv_user
                ID 'ACTVT'      FIELD '01'.

              DATA(lv_create_granted) = COND #( WHEN sy-subrc EQ 0 THEN abap_true
                                                                   ELSE abap_false ).

              IF lv_create_granted EQ abap_true.
                " Proceed to create the Work Order
                " Only if User has access to create a Work Order
                lv_message = zcl_work_order_crud_hand_1127=>get_instance( )->create_work_order(
                                                                            iv_customer_id   = lv_customer_id
                                                                            iv_technician_id = lv_technician_id
                                                                            iv_priority      = lv_priority ).

                " Display Resulting Message
                out->write( lv_message ).

              ELSE.
                " No Access to create a Work Order
                out->write( |You do not have access to create a Work Order| ).
              ENDIF.

            ELSE.
              " Work Order could not be created
              out->write( 'Work Order could not be created' ).
            ENDIF.

          WHEN 2.
            "************ UPDATE WORK ORDER *************************
            lv_valid = zcl_work_order_validator_1127=>get_instance( )->validate_update_order(
                                                                      iv_work_order_id = lv_work_order_id
                                                                      iv_status        = lv_status ).

            IF lv_valid EQ abap_true.

              " Fetch the Work Order Details
              ls_work_order = zcl_work_order_crud_hand_1127=>get_instance( )->read_work_order(
                                                                            iv_work_order_id = lv_work_order_id
                                                                            iv_status        = lv_status ).

              " Validate if the user has access to create the Work Order
              AUTHORITY-CHECK OBJECT 'ZAO_U_1127'
                ID 'ZAF_U_1127' FIELD lv_user
                ID 'ACTVT'      FIELD '02'.

              DATA(lv_change_granted) = COND #( WHEN sy-subrc EQ 0 THEN abap_true
                                                                   ELSE abap_false ).

              IF lv_change_granted EQ abap_true.

                " Carry out the update process
                lv_message = zcl_work_order_crud_hand_1127=>get_instance(  )->update_work_order(
                                                                             iv_work_order_id = lv_work_order_id
                                                                             iv_status        = lv_status
                                                                             is_work_order    = ls_work_order ).

                " Display Resulting Message
                out->write( lv_message ).

              ELSE.
                " No Access to change a Work Order
                out->write( |You do not have access to change a Work Order| ).
              ENDIF.

            ELSE.
              " Work Order Could not be Updated
              out->write( 'Work Order could not be updated' ).
            ENDIF.

          WHEN 3.
            "************ DELETE WORK ORDER *************************
            lv_valid = zcl_work_order_validator_1127=>get_instance(  )->validate_delete_order(
                                                                       iv_work_order_id = lv_work_order_id
                                                                       iv_status        = lv_status ).

            IF lv_valid EQ abap_true.

              " Fetch the Work Order Details
              ls_work_order = zcl_work_order_crud_hand_1127=>get_instance( )->read_work_order(
                                                                            iv_work_order_id = lv_work_order_id
                                                                            iv_status        = lv_status ).

              " Validate if the user has access to create the Work Order
              AUTHORITY-CHECK OBJECT 'ZAO_U_1127'
                ID 'ZAF_U_1127' FIELD lv_user
                ID 'ACTVT'      FIELD '06'.

              DATA(lv_delete_granted) = COND #( WHEN sy-subrc EQ 0 THEN abap_true
                                                                   ELSE abap_false ).

              IF lv_delete_granted EQ abap_true.

                " Proceed to Delete the Work Order
                lv_message = zcl_work_order_crud_hand_1127=>get_instance(  )->delete_work_order(
                                                                             iv_work_order_id = lv_work_order_id
                                                                             iv_status        = lv_status
                                                                             is_work_order    = ls_work_order ).

                " Display Resulting Message
                out->write( lv_message ).

              ELSE.
                " No Access to delete a Work Order
                out->write( |You do not have access to delete a Work Order| ).
              ENDIF.

            ELSE.
              " Work Order could not be deleted
              out->write( 'Work Order could not be deleted' ).
            ENDIF.

          WHEN OTHERS.
            " Unknown Process
            out->write( 'Unknown Process' ).

        ENDCASE.

      CATCH cx_root INTO DATA(lx_excep).
        out->write( lx_excep->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
