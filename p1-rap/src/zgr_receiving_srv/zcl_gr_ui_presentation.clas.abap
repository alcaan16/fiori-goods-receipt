"! <p class="shorttext synchronized">Textos y criticidad de estado para la interfaz Fiori</p>
"! Logica de presentacion pura: sin base de datos, sin business object y sin
"! framework, igual que las clases de reglas de negocio. Los elementos virtuales
"! de las proyecciones delegan aqui para poder probarlo con ABAP Unit.
"!
"! Escala de criticidad de Fiori: 0 neutro, 1 negativo (rojo),
"! 2 critico (amarillo), 3 positivo (verde).
CLASS zcl_gr_ui_presentation DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.
    TYPES status_text TYPE c LENGTH 20.
    TYPES criticality TYPE i.

    CONSTANTS:
      BEGIN OF criticality_level,
        neutral  TYPE criticality VALUE 0,
        negative TYPE criticality VALUE 1,
        critical TYPE criticality VALUE 2,
        positive TYPE criticality VALUE 3,
      END OF criticality_level.

    "! Dias de margen antes de la caducidad en los que el lote sale en amarillo
    CONSTANTS expiry_warning_days TYPE i VALUE 2.

    CLASS-METHODS receipt_status_text
      IMPORTING status        TYPE zgr_receipt-overall_status
      RETURNING VALUE(result) TYPE status_text.

    CLASS-METHODS receipt_status_criticality
      IMPORTING status        TYPE zgr_receipt-overall_status
      RETURNING VALUE(result) TYPE criticality.

    CLASS-METHODS item_status_text
      IMPORTING status        TYPE zgr_rec_item-item_status
      RETURNING VALUE(result) TYPE status_text.

    CLASS-METHODS item_status_criticality
      IMPORTING status        TYPE zgr_rec_item-item_status
      RETURNING VALUE(result) TYPE criticality.

    CLASS-METHODS batch_status_text
      IMPORTING status        TYPE zgr_batch-batch_status
      RETURNING VALUE(result) TYPE status_text.

    CLASS-METHODS batch_status_criticality
      IMPORTING status        TYPE zgr_batch-batch_status
      RETURNING VALUE(result) TYPE criticality.

    "! Dias que le quedan al lote; negativo si ya ha caducado
    CLASS-METHODS days_to_expiry
      IMPORTING expiry_date   TYPE d
                today         TYPE d
      RETURNING VALUE(result) TYPE i.

    CLASS-METHODS expiry_criticality
      IMPORTING expiry_date   TYPE d
                today         TYPE d
      RETURNING VALUE(result) TYPE criticality.

    "! Peso medio por pieza; cero si no hay unidades
    CLASS-METHODS weight_per_piece
      IMPORTING weight        TYPE zgr_receipt-total_weight
                quantity      TYPE zgr_receipt-total_quantity
      RETURNING VALUE(result) TYPE zgr_receipt-total_weight.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_gr_ui_presentation IMPLEMENTATION.

  METHOD receipt_status_text.
    result = SWITCH #( status
                       WHEN '1' THEN 'Borrador'
                       WHEN '2' THEN 'En revisión'
                       WHEN '3' THEN 'Registrada' ).
  ENDMETHOD.


  METHOD receipt_status_criticality.
    result = SWITCH #( status
                       WHEN '1' THEN criticality_level-neutral
                       WHEN '2' THEN criticality_level-critical
                       WHEN '3' THEN criticality_level-positive
                       ELSE criticality_level-neutral ).
  ENDMETHOD.


  METHOD item_status_text.
    result = SWITCH #( status
                       WHEN '1' THEN 'Sin desviación'
                       WHEN '2' THEN 'Con desviación'
                       WHEN '3' THEN 'Desviación aceptada' ).
  ENDMETHOD.


  METHOD item_status_criticality.
    " Una desviacion aceptada no es un error: alguien con criterio la ha
    " resuelto con su motivo. Por eso va en amarillo, no en rojo ni en verde.
    result = SWITCH #( status
                       WHEN '1' THEN criticality_level-positive
                       WHEN '2' THEN criticality_level-negative
                       WHEN '3' THEN criticality_level-critical
                       ELSE criticality_level-neutral ).
  ENDMETHOD.


  METHOD batch_status_text.
    result = SWITCH #( status
                       WHEN '1' THEN 'Libre'
                       WHEN '2' THEN 'Bloqueado'
                       WHEN '3' THEN 'En inspección' ).
  ENDMETHOD.


  METHOD batch_status_criticality.
    result = SWITCH #( status
                       WHEN '1' THEN criticality_level-positive
                       WHEN '2' THEN criticality_level-negative
                       WHEN '3' THEN criticality_level-critical
                       ELSE criticality_level-neutral ).
  ENDMETHOD.


  METHOD days_to_expiry.
    IF expiry_date IS INITIAL.
      RETURN.
    ENDIF.

    result = expiry_date - today.
  ENDMETHOD.


  METHOD expiry_criticality.
    IF expiry_date IS INITIAL.
      result = criticality_level-neutral.
      RETURN.
    ENDIF.

    DATA(days_left) = days_to_expiry( expiry_date = expiry_date
                                      today       = today ).

    result = COND #( WHEN days_left < 0                    THEN criticality_level-negative
                     WHEN days_left <= expiry_warning_days THEN criticality_level-critical
                     ELSE criticality_level-positive ).
  ENDMETHOD.


  METHOD weight_per_piece.
    IF quantity <= 0.
      RETURN.
    ENDIF.

    result = weight / quantity.
  ENDMETHOD.

ENDCLASS.
