"! <p class="shorttext synchronized">Elementos virtuales de la entrada de mercancia</p>
"! Calcula para la interfaz el texto y el color del estado y el peso medio
"! por pieza. La logica vive en ZCL_GR_UI_PRESENTATION, que tiene sus tests.
CLASS zcl_gr_receipt_ve DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_gr_receipt_ve IMPLEMENTATION.

  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    LOOP AT it_requested_calc_elements INTO DATA(element).
      CASE element.
        WHEN 'OVERALLSTATUSTEXT' OR 'OVERALLSTATUSCRITICALITY'.
          INSERT CONV #( 'OVERALLSTATUS' ) INTO TABLE et_requested_orig_elements.
        WHEN 'WEIGHTPERPIECE'.
          INSERT CONV #( 'TOTALWEIGHT' ) INTO TABLE et_requested_orig_elements.
          INSERT CONV #( 'TOTALQUANTITY' ) INTO TABLE et_requested_orig_elements.
      ENDCASE.
    ENDLOOP.
  ENDMETHOD.


  METHOD if_sadl_exit_calc_element_read~calculate.
    DATA receipts TYPE STANDARD TABLE OF zc_grreceipttp WITH DEFAULT KEY.

    receipts = CORRESPONDING #( it_original_data ).

    LOOP AT receipts ASSIGNING FIELD-SYMBOL(<receipt>).
      <receipt>-overallstatustext        = zcl_gr_ui_presentation=>receipt_status_text( <receipt>-overallstatus ).
      <receipt>-overallstatuscriticality = zcl_gr_ui_presentation=>receipt_status_criticality( <receipt>-overallstatus ).
      <receipt>-weightperpiece           = zcl_gr_ui_presentation=>weight_per_piece(
                                             weight   = <receipt>-totalweight
                                             quantity = <receipt>-totalquantity ).
    ENDLOOP.

    ct_calculated_data = CORRESPONDING #( receipts ).
  ENDMETHOD.

ENDCLASS.
