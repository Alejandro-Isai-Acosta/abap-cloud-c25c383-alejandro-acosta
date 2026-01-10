CLASS zcl_work_order_crud_hand_1127 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    CLASS-METHODS: get_instance RETURNING VALUE(ro_instance) TYPE REF TO zcl_work_order_crud_hand_1127.

    METHODS:
      create_work_order IMPORTING iv_customer_id    TYPE string
                                  iv_technician_id  TYPE string
                                  iv_priority       TYPE string
                        RETURNING VALUE(rv_message) TYPE string,

      read_work_order IMPORTING iv_work_order_id       TYPE string
                                iv_status              TYPE string
                      RETURNING VALUE(rs_work_or_1127) TYPE zta_work_or_1127,

      update_work_order IMPORTING iv_work_order_id  TYPE string
                                  iv_status         TYPE string
                                  is_work_order     TYPE zta_work_or_1127
                        RETURNING VALUE(rv_message) TYPE string,

      delete_work_order IMPORTING iv_work_order_id  TYPE string
                                  iv_status         TYPE string
                                  is_work_order     TYPE zta_work_or_1127
                        RETURNING VALUE(rv_message) TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.
    CLASS-DATA: go_instance TYPE REF TO zcl_work_order_crud_hand_1127.

ENDCLASS.


CLASS zcl_work_order_crud_hand_1127 IMPLEMENTATION.

  METHOD get_instance.

    TRY.
        IF go_instance IS NOT BOUND.
          go_instance = NEW #(  ).
        ENDIF.

        ro_instance = go_instance.

      CATCH cx_root INTO DATA(lx_excep) ##NO_HANDLER.
        " Return or handle Error message
    ENDTRY.

  ENDMETHOD.

  METHOD create_work_order.

    CONSTANTS: lc_min_range TYPE c LENGTH 10     VALUE '7000000001',
               lc_max_range TYPE c LENGTH 10     VALUE '7999999999',
               lc_status_pe TYPE zde_status_1127 VALUE 'PE'.

    DATA: lv_max_work_order TYPE c LENGTH 10,
          lv_max_num        TYPE c LENGTH 10,
          lv_next_num       TYPE c LENGTH 10,
          lv_new_work_order TYPE c LENGTH 10,
          lv_work_order_len TYPE i.

    DATA: lt_work_order TYPE STANDARD TABLE OF zta_work_or_1127.

    TRY.
        " Step 1: find the max existing work order starting with 7*
        SELECT MAX( work_order_id )
        FROM zta_work_or_1127
        INTO @lv_max_work_order.

        IF lv_max_work_order IS INITIAL.
          " There is no work order yet created, hence, start from the MIN range
          lv_new_work_order = lc_min_range.
        ELSE.
          " Extract numeric part after '7' and convert it into integer
          lv_work_order_len = strlen( lv_max_work_order ).

          lv_work_order_len = lv_work_order_len - 1.

          lv_max_num = lv_max_work_order+1(lv_work_order_len).

          " Add consecutive value to be created as work Order
          lv_next_num = lv_max_num + 1.

          " Format the new work order with prefix '7' and leading zeros(total length 10)
          lv_new_work_order = |7{ lv_next_num ALPHA = IN WIDTH = 9 }|.
        ENDIF.

        " Check if next number does not exceeds the max range
        IF lv_new_work_order >= lc_min_range AND lv_new_work_order <= lc_max_range.

          " Populate the require Structure
          APPEND INITIAL LINE TO lt_work_order ASSIGNING FIELD-SYMBOL(<lfs_work_order>).
          <lfs_work_order>-work_order_id = lv_new_work_order.
          <lfs_work_order>-customer_id   = iv_customer_id.
          <lfs_work_order>-technician_id = iv_technician_id.
          <lfs_work_order>-creation_date = cl_abap_context_info=>get_system_date( ).
          <lfs_work_order>-status        = lc_status_pe.
          <lfs_work_order>-priority      = iv_priority.
          <lfs_work_order>-description   = 'Customer Assistance Required'.

          INSERT zta_work_or_1127 FROM TABLE @lt_work_order.

          IF sy-subrc EQ 0.
            " New Work Order Inserted
            rv_message = |Work Order: { lv_new_work_order } has been created in table: zta_work_or_1127 |.
          ELSE.
            " New Work Order could not be Inserted
            rv_message = |Work Order: { lv_new_work_order } could not be created in table: zta_work_or_1127 |.
          ENDIF.
        ENDIF.

      CATCH cx_root INTO DATA(lx_excep) ##NO_HANDLER.
        " Handle Error message
    ENDTRY.

  ENDMETHOD.

  METHOD read_work_order.

    TRY.
        " Validate if entered work Order exists
        SELECT SINGLE FROM zta_work_or_1127
        FIELDS *
        WHERE work_order_id EQ @iv_work_order_id
        INTO @rs_work_or_1127.

        IF sy-subrc EQ 0 AND rs_work_or_1127-work_order_id IS NOT INITIAL.
          " Work Order exists
        ENDIF.

      CATCH cx_root INTO DATA(lx_excep).

    ENDTRY.

  ENDMETHOD.

  METHOD update_work_order.

    CONSTANTS: lc_co TYPE zde_status_1127 VALUE 'CO', " Completed Status
               lc_pe TYPE zde_status_1127 VALUE 'PE'. " Pending Status

    DATA: lt_update_work_order  TYPE STANDARD TABLE OF zta_work_or_1127,
          lt_work_order_history TYPE STANDARD TABLE OF zta_work_l_1127.

    TRY.
        " Only Update those Work Orders whose Status is "PE" -> Pending
        IF is_work_order-status EQ lc_pe.

          " Work Order exists, carry out the update
          APPEND INITIAL LINE TO lt_update_work_order ASSIGNING FIELD-SYMBOL(<lfs_upd_work_order>).
          <lfs_upd_work_order> = CORRESPONDING #( is_work_order ).

          " Only change status from "PE" to "CO"
          <lfs_upd_work_order>-status = lc_co.

          " Update Work Order
          MODIFY zta_work_or_1127 FROM TABLE @lt_update_work_order.

          IF sy-subrc EQ 0.
            rv_message = |Work Order: { <lfs_upd_work_order>-work_order_id  } has been modified|.
            " Create the history id for the Work Order modified
            APPEND INITIAL LINE TO lt_work_order_history ASSIGNING FIELD-SYMBOL(<lfs_wo_history>).

            " History ID -> UUD -> Unique Unique Identifier as log
            <lfs_wo_history>-history_id         = cl_system_uuid=>create_uuid_x16_static( ).
            <lfs_wo_history>-work_order_id      = is_work_order-work_order_id.
            <lfs_wo_history>-modification_date  = cl_abap_context_info=>get_system_date( ).
            <lfs_wo_history>-change_description = |Status changed from "PE" to CO"|.

            MODIFY zta_work_l_1127 FROM TABLE @lt_work_order_history.

          ELSE.
            rv_message = |Work Order: { <lfs_upd_work_order>-work_order_id  } could not be modified|.
          ENDIF.

        ELSE.
          " This Work Order is not Under "PE" status
          rv_message = |Work Order: { is_work_order-work_order_id  } has not "PE" status|.
        ENDIF.

      CATCH cx_root INTO DATA(ls_excep).

    ENDTRY.

  ENDMETHOD.

  METHOD delete_work_order.

    CONSTANTS: lc_pe TYPE zde_status_1127 VALUE 'PE'. " Pending Status.

    TRY.
        " Only Update those Work Orders whose Status is "PE" -> Pending
        IF is_work_order-status EQ lc_pe.
          " Delete the supplied Work Order
          DELETE FROM zta_work_or_1127
          WHERE work_order_id EQ @iv_work_order_id.

          IF sy-subrc EQ 0.
            rv_message = |Work Order: { iv_work_order_id } has been deleted|.
          ENDIF.

        ELSE.
          rv_message = |Work Order: { iv_work_order_id } has not status "PE"|.
        ENDIF.

      CATCH cx_root INTO DATA(lx_excep).

    ENDTRY.

  ENDMETHOD.

ENDCLASS.
