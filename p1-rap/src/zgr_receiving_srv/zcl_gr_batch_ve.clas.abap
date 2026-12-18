"! <p class="shorttext synchronized">Elementos virtuales del lote</p>
"! Calcula para la interfaz el texto y el color del estado del lote, los dias
"! hasta la caducidad y su color. La logica vive en ZCL_GR_UI_PRESENTATION.
CLASS zcl_gr_batch_ve DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_gr_batch_ve IMPLEMENTATION.

  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    LOOP AT it_requested_calc_elements INTO DATA(element).
      CASE element.
        WHEN 'BATCHSTATUSTEXT' OR 'BATCHSTATUSCRITICALITY'.
          INSERT CONV #( 'BATCHSTATUS' ) INTO TABLE et_requested_orig_elements.
        WHEN 'DAYSTOEXPIRY' OR 'EXPIRYCRITICALITY'.
          INSERT CONV #( 'EXPIRYDATE' ) INTO TABLE et_requested_orig_elements.
      ENDCASE.
    ENDLOOP.
  ENDMETHOD.


  METHOD if_sadl_exit_calc_element_read~calculate.
    DATA batches TYPE STANDARD TABLE OF zc_grbatchtp WITH DEFAULT KEY.

    batches = CORRESPONDING #( it_original_data ).
    DATA(today) = cl_abap_context_info=>get_system_date( ).

    LOOP AT batches ASSIGNING FIELD-SYMBOL(<batch>).
      <batch>-batchstatustext        = zcl_gr_ui_presentation=>batch_status_text( <batch>-batchstatus ).
      <batch>-batchstatuscriticality = zcl_gr_ui_presentation=>batch_status_criticality( <batch>-batchstatus ).
      <batch>-daystoexpiry           = zcl_gr_ui_presentation=>days_to_expiry(
                                         expiry_date = <batch>-expirydate
                                         today       = today ).
      <batch>-expirycriticality      = zcl_gr_ui_presentation=>expiry_criticality(
                                         expiry_date = <batch>-expirydate
                                         today       = today ).
    ENDLOOP.

    ct_calculated_data = CORRESPONDING #( batches ).
  ENDMETHOD.

ENDCLASS.
