CLASS zcl_work_order_validator_1127 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CLASS-METHODS:
      get_instance RETURNING VALUE(ro_instance) TYPE REF TO zcl_work_order_validator_1127.

    METHODS:
      validate_create_order IMPORTING iv_customer_id   TYPE string
                                      iv_technician_id TYPE string
                                      iv_priority      TYPE string
                            RETURNING VALUE(rv_valid)  TYPE abap_bool,

      validate_update_order IMPORTING iv_work_order_id TYPE string
                                      iv_status        TYPE string
                            RETURNING VALUE(rv_valid)  TYPE abap_bool,

      validate_delete_order IMPORTING iv_work_order_id TYPE string
                                      iv_status        TYPE string
                            RETURNING VALUE(rv_valid)  TYPE abap_bool,

      validate_status_and_priority IMPORTING iv_status       TYPE string
                                             iv_priority     TYPE string
                                   RETURNING VALUE(rv_valid) TYPE abap_bool.

  PROTECTED SECTION.
  PRIVATE SECTION.

    CLASS-DATA: go_instance TYPE REF TO zcl_work_order_validator_1127.

    METHODS:
      check_customer_exists IMPORTING iv_customer_id   TYPE string
                            RETURNING VALUE(rv_exists) TYPE abap_bool,

      check_technician_exists IMPORTING iv_technician_id TYPE string
                              RETURNING VALUE(rv_exists) TYPE abap_bool,

      check_order_exists IMPORTING iv_work_order_id TYPE string
                         RETURNING VALUE(rv_exists) TYPE abap_bool,

      check_order_history IMPORTING iv_work_order_id TYPE string
                          RETURNING VALUE(rv_exists) TYPE abap_bool.

ENDCLASS.

CLASS zcl_work_order_validator_1127 IMPLEMENTATION.

  METHOD get_instance.

    TRY.
        IF go_instance IS NOT BOUND.
          go_instance = NEW #( ).
        ENDIF.

        ro_instance = go_instance.

      CATCH cx_root INTO DATA(lx_excep).
        " Return any error in case
    ENDTRY.

  ENDMETHOD.

  METHOD validate_create_order.

    TRY.
        " Validating that the customer entered from the External App exists
        DATA(lv_customer_exists) = check_customer_exists( iv_customer_id ).

        IF lv_customer_exists EQ abap_false.
          rv_valid = abap_false.
          RETURN.
        ENDIF.

        " Validating that the technician entered from the External App exists
        DATA(lv_technician_exists) = check_technician_exists( iv_technician_id ).

        IF lv_technician_exists EQ abap_false.
          rv_valid = abap_false.
          RETURN.
        ENDIF.

        " Validating Priority
        " If "iv_status" importing parameter is provided with "space",
        " this means, this is for -> Work Order Creation Process
        DATA(lv_valid_priority) = validate_status_and_priority( iv_status   = space
                                                                iv_priority = iv_priority ).

        IF lv_valid_priority EQ abap_false.
          rv_valid = abap_false.
          RETURN.
        ENDIF.

        " All validations were passed
        rv_valid = abap_true.

      CATCH cx_root INTO DATA(lx_excep).
        " Return or handle Error message
    ENDTRY.

  ENDMETHOD.

  METHOD validate_update_order.

    CONSTANTS: lc_pe_status TYPE zde_status_1127 VALUE 'PE'.

    TRY.
        " Validating that the Work Order exists in the database
        DATA(lv_work_order_exists) = check_order_exists( iv_work_order_id ).

        IF lv_work_order_exists EQ abap_false.
          rv_valid = abap_false.
          RETURN.
        ENDIF.

        " Validating Status
        " If "iv_priority" importing parameter is provided with "space",
        " this means, this is for -> Work Order Update Process
        DATA(lv_valid_status) = validate_status_and_priority( iv_status   = iv_status
                                                              iv_priority = space ).

        IF lv_valid_status EQ abap_false.
          rv_valid = abap_false.
          RETURN.
        ENDIF.

        " Only Work Orders whose status is "PE" pending, can be updated
        IF iv_status NE lc_pe_status.
          rv_valid = abap_false.
          RETURN.
        ENDIF.

        " All validations were passed
        rv_valid = abap_true.

      CATCH cx_root INTO DATA(lx_excep).
        " Return or handle Error message
    ENDTRY.

  ENDMETHOD.

  METHOD validate_delete_order.

    CONSTANTS: lc_pe_status TYPE zde_status_1127 VALUE 'PE'.

    TRY.
        " Validating that the Work Order exists in the database
        DATA(lv_work_order_exists) = check_order_exists( iv_work_order_id ).

        IF lv_work_order_exists EQ abap_false.
          rv_valid = abap_false.
          RETURN.
        ENDIF.

        " Validating Status
        " If "iv_priority" importing parameter is provided with "space",
        " this means, this is for -> Work Order Update Process
        DATA(lv_valid_status) = validate_status_and_priority( iv_status   = iv_status
                                                              iv_priority = space ).

        IF lv_valid_status EQ abap_false.
          rv_valid = abap_false.
          RETURN.
        ENDIF.

        " Only Work Orders whose status is "PE" pending, can be updated
        IF iv_status NE lc_pe_status.
          rv_valid = abap_false.
          RETURN.
        ENDIF.

        " Check if the order has a history, if it has been modified before
        DATA(lv_has_history) = check_order_history( iv_work_order_id ).

        IF lv_has_history EQ abap_true.
          rv_valid = abap_false.
          RETURN.
        ENDIF.

        " All validations are passed
        rv_valid = abap_true.

      CATCH cx_root INTO DATA(lx_excep).

    ENDTRY.

  ENDMETHOD.

  METHOD validate_status_and_priority.

    TRY.
        " Only execute this logic when Status is Provided -> Work Order Modification Process
        IF iv_status IS NOT INITIAL.
          " Fetch if entered status is a valid one
          SELECT SINGLE FROM zta_status_1127
          FIELDS *
          WHERE status_code EQ @iv_status
          INTO @DATA(ls_valid_status).

          IF sy-subrc EQ 0  AND ls_valid_status-status_code IS NOT INITIAL.
            " Valid Status Code
            rv_valid = abap_true.
          ENDIF.
        ENDIF.

        " Only Execute this logic when priority is Provided -> Work Order creation Process
        IF iv_priority IS NOT INITIAL.
          " Fetch if entered priority is a valid value
          SELECT SINGLE FROM zta_priorit_1127
          FIELDS *
          WHERE priority_code EQ @iv_priority
          INTO @DATA(ls_priority).

          IF sy-subrc EQ 0 AND ls_priority-priority_code IS NOT INITIAL.
            " Priority Code exists
            rv_valid = abap_true.
          ENDIF.
        ENDIF.

      CATCH cx_root INTO DATA(lx_excep).
        " Return or handle Error message
    ENDTRY.

  ENDMETHOD.

  METHOD check_customer_exists.

    TRY.
        " Fetch if entered customer ID exists in the database
        SELECT SINGLE FROM zta_custome_1127
        FIELDS *
         WHERE customer_id EQ @Iv_customer_id
         INTO @DATA(ls_customer_exists).

        IF sy-subrc EQ 0 AND ls_customer_exists-customer_id IS NOT INITIAL.
          " Customer ID Exists
          rv_exists = abap_true.
        ENDIF.

      CATCH cx_root INTO DATA(lx_excep).
        " Return or handle Error message
    ENDTRY.

  ENDMETHOD.

  METHOD check_technician_exists.

    TRY.
        " Fetch if entered technician ID exists in the database
        SELECT SINGLE FROM zta_technic_1127
        FIELDS *
        WHERE technician_id EQ @iv_technician_id
        INTO @DATA(ls_technician_exists).

        IF sy-subrc EQ 0 AND ls_technician_exists-technician_id IS NOT INITIAL.
          " Technician ID Exists
          rv_exists = abap_true.
        ENDIF.

      CATCH cx_root INTO DATA(lx_excep).
        " Return or handle Error message
    ENDTRY.

  ENDMETHOD.

  METHOD check_order_exists.

    TRY.
        " Fetch Work Order in data base to validate if exists or not
        SELECT SINGLE FROM zta_work_or_1127
        FIELDS *
        WHERE work_order_id EQ @iv_work_order_id
        INTO @DATA(ls_work_order_exists).

        IF sy-subrc EQ 0 AND ls_work_order_exists-work_order_id IS NOT INITIAL.
          " Entered Work Order Exists
          rv_exists = abap_true.
        ENDIF.

      CATCH cx_root INTO DATA(lx_excep).
        " Return or handle Error message
    ENDTRY.

  ENDMETHOD.

  METHOD check_order_history.

    TRY.
        " Validate if entered work order has any history
        SELECT FROM zta_work_l_1127
        FIELDS history_id,
               work_order_id,
               modification_date,
               change_description
        WHERE work_order_id EQ @iv_work_order_id
        INTO TABLE @DATA(lt_history_exists).

        IF sy-subrc EQ 0 AND lt_history_exists IS NOT INITIAL.
          " History record found
          rv_exists = abap_true.
        ENDIF.

      CATCH cx_root INTO DATA(lx_excep).
        " Return or handle Error message
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
