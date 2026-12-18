"! <p class="shorttext synchronized">Elementos virtuales de la posicion de entrada</p>
"! Calcula para la interfaz el texto y el color del estado de la posicion.
"! La logica vive en ZCL_GR_UI_PRESENTATION, que tiene sus tests.
CLASS zcl_gr_item_ve DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_gr_item_ve IMPLEMENTATION.

  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    LOOP AT it_requested_calc_elements INTO DATA(element).
      CASE element.
        WHEN 'ITEMSTATUSTEXT' OR 'ITEMSTATUSCRITICALITY'.
          INSERT CONV #( 'ITEMSTATUS' ) INTO TABLE et_requested_orig_elements.
      ENDCASE.
    ENDLOOP.
  ENDMETHOD.


  METHOD if_sadl_exit_calc_element_read~calculate.
    DATA items TYPE STANDARD TABLE OF zc_gritemtp WITH DEFAULT KEY.

    items = CORRESPONDING #( it_original_data ).

    LOOP AT items ASSIGNING FIELD-SYMBOL(<item>).
      <item>-itemstatustext        = zcl_gr_ui_presentation=>item_status_text( <item>-itemstatus ).
      <item>-itemstatuscriticality = zcl_gr_ui_presentation=>item_status_criticality( <item>-itemstatus ).
    ENDLOOP.

    ct_calculated_data = CORRESPONDING #( items ).
  ENDMETHOD.

ENDCLASS.
