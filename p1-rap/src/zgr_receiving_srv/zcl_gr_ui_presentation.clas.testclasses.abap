"! Tests de la logica de presentacion: calculo puro, sin base de datos
"! ni framework, igual que el resto de clases de P1.
CLASS ltc_ui_presentation DEFINITION FINAL
  FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    CONSTANTS today TYPE d VALUE '20261201'.

    METHODS receipt_draft_is_neutral     FOR TESTING.
    METHODS receipt_posted_is_positive   FOR TESTING.
    METHODS receipt_status_has_text      FOR TESTING.
    METHODS item_deviation_is_negative   FOR TESTING.
    METHODS item_accepted_is_critical    FOR TESTING.
    METHODS batch_blocked_is_negative    FOR TESTING.
    METHODS unknown_status_has_no_text   FOR TESTING.
    METHODS expired_batch_is_negative    FOR TESTING.
    METHODS expiry_in_margin_is_critical FOR TESTING.
    METHODS expiry_far_away_is_positive  FOR TESTING.
    METHODS no_expiry_date_is_neutral    FOR TESTING.
    METHODS weight_per_piece_divides     FOR TESTING.
    METHODS weight_per_piece_rounds      FOR TESTING.
    METHODS weight_per_piece_zero_units  FOR TESTING.
ENDCLASS.



CLASS ltc_ui_presentation IMPLEMENTATION.

  METHOD receipt_draft_is_neutral.
    cl_abap_unit_assert=>assert_equals(
      exp = zcl_gr_ui_presentation=>criticality_level-neutral
      act = zcl_gr_ui_presentation=>receipt_status_criticality( '1' ) ).
  ENDMETHOD.


  METHOD receipt_posted_is_positive.
    cl_abap_unit_assert=>assert_equals(
      exp = zcl_gr_ui_presentation=>criticality_level-positive
      act = zcl_gr_ui_presentation=>receipt_status_criticality( '3' ) ).
  ENDMETHOD.


  METHOD receipt_status_has_text.
    DATA expected TYPE zcl_gr_ui_presentation=>status_text VALUE 'Registrada'.

    cl_abap_unit_assert=>assert_equals(
      exp = expected
      act = zcl_gr_ui_presentation=>receipt_status_text( '3' ) ).
  ENDMETHOD.


  METHOD item_deviation_is_negative.
    cl_abap_unit_assert=>assert_equals(
      exp = zcl_gr_ui_presentation=>criticality_level-negative
      act = zcl_gr_ui_presentation=>item_status_criticality( '2' ) ).
  ENDMETHOD.


  METHOD item_accepted_is_critical.
    cl_abap_unit_assert=>assert_equals(
      exp = zcl_gr_ui_presentation=>criticality_level-critical
      act = zcl_gr_ui_presentation=>item_status_criticality( '3' ) ).
  ENDMETHOD.


  METHOD batch_blocked_is_negative.
    cl_abap_unit_assert=>assert_equals(
      exp = zcl_gr_ui_presentation=>criticality_level-negative
      act = zcl_gr_ui_presentation=>batch_status_criticality( '2' ) ).
  ENDMETHOD.


  METHOD unknown_status_has_no_text.
    cl_abap_unit_assert=>assert_initial(
      act = zcl_gr_ui_presentation=>item_status_text( '9' ) ).
  ENDMETHOD.


  METHOD expired_batch_is_negative.
    cl_abap_unit_assert=>assert_equals(
      exp = zcl_gr_ui_presentation=>criticality_level-negative
      act = zcl_gr_ui_presentation=>expiry_criticality( expiry_date = '20261130'
                                                        today       = today ) ).
  ENDMETHOD.


  METHOD expiry_in_margin_is_critical.
    " Le quedan 2 dias: justo en el margen de aviso
    cl_abap_unit_assert=>assert_equals(
      exp = zcl_gr_ui_presentation=>criticality_level-critical
      act = zcl_gr_ui_presentation=>expiry_criticality( expiry_date = '20261203'
                                                        today       = today ) ).
  ENDMETHOD.


  METHOD expiry_far_away_is_positive.
    cl_abap_unit_assert=>assert_equals(
      exp = zcl_gr_ui_presentation=>criticality_level-positive
      act = zcl_gr_ui_presentation=>expiry_criticality( expiry_date = '20261210'
                                                        today       = today ) ).
  ENDMETHOD.


  METHOD no_expiry_date_is_neutral.
    DATA no_date TYPE d.

    cl_abap_unit_assert=>assert_equals(
      exp = zcl_gr_ui_presentation=>criticality_level-neutral
      act = zcl_gr_ui_presentation=>expiry_criticality( expiry_date = no_date
                                                        today       = today ) ).
  ENDMETHOD.


  METHOD weight_per_piece_divides.
    " 500 piezas y 6.500 kg: 13 kg por pieza (el caso del README de P1)
    DATA expected TYPE zgr_receipt-total_weight VALUE '13.000'.

    cl_abap_unit_assert=>assert_equals(
      exp = expected
      act = zcl_gr_ui_presentation=>weight_per_piece( weight   = 6500
                                                      quantity = 500 ) ).
  ENDMETHOD.


  METHOD weight_per_piece_rounds.
    " Primera entrada de demostracion: 1.885,4 kg en 820 piezas
    DATA weight   TYPE zgr_receipt-total_weight VALUE '1885.400'.
    DATA expected TYPE zgr_receipt-total_weight VALUE '2.299'.

    cl_abap_unit_assert=>assert_equals(
      exp = expected
      act = zcl_gr_ui_presentation=>weight_per_piece( weight   = weight
                                                      quantity = 820 ) ).
  ENDMETHOD.


  METHOD weight_per_piece_zero_units.
    cl_abap_unit_assert=>assert_initial(
      act = zcl_gr_ui_presentation=>weight_per_piece( weight   = 100
                                                      quantity = 0 ) ).
  ENDMETHOD.

ENDCLASS.
