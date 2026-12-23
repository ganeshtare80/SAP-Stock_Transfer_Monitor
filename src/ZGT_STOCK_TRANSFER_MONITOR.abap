*&---------------------------------------------------------------------*
*& Report ZGT_STOCK_TRANSFER_MONITOR

REPORT ZGT_STOCK_TRANSFER_MONITOR.

INCLUDE zgt_stock_top.
INCLUDE zgt_stock_ss.
INCLUDE zgt_stock_f01.
INCLUDE zgt_stock_alv.

START-OF-SELECTION.

PERFORM get_stock_data.

PERFORM prepare_stock_data.

PERFORM calculations.

PERFORM Stock_Status.     "Stock status and Remarks determination

PERFORM filter_stock_type.    "Operation on Pushbutton

PERFORM filter_expired_cbox.   "Filter through Expired checkbox

PERFORM generate_serial_number.

IF lt_final IS INITIAL.
  MESSAGE 'No records found for the given selection' TYPE 'I'.
  RETURN.
ENDIF.

PERFORM display_alv.
