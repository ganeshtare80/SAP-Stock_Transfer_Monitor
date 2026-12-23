*&---------------------------------------------------------------------*
*& Include          ZGT_STOCK_F01
*&---------------------------------------------------------------------*

FORM get_stock_data.

  SELECT _mchb~matnr,
         _mchb~werks,
         _mchb~lgort,
         _mchb~charg,
         _mchb~clabs,
         _mchb~cinsm,
         _mchb~cspem,
         _makt~maktx,
         _mara~matkl,
         _mara~meins,
         _T001W~name1,
         _T001L~lgobe,
         _mch1~hsdat,
         _mch1~vfdat FROM MCHB AS _mchb LEFT OUTER JOIN makt AS _makt ON _mchb~matnr = _makt~matnr
                                                                      AND _makt~spras = @sy-langu
                                                   INNER JOIN mara AS _mara ON _mchb~matnr = _mara~matnr
                                                   LEFT OUTER JOIN T001W AS _T001W ON _mchb~werks = _T001W~werks
                                                   LEFT OUTER JOIN T001L AS _T001L ON _mchb~werks = _T001L~werks
                                                                                  AND _mchb~lgort = _T001L~lgort
                                                   LEFT OUTER JOIN mch1 AS _mch1 ON _mchb~matnr = _mch1~matnr
                                                                                AND _mchb~charg = _mch1~charg
                                                   INTO CORRESPONDING FIELDS OF TABLE @lt_stock_dtl
                                                   WHERE _mchb~matnr IN @s_matnr
                                                     AND _mchb~werks IN @s_werks
                                                     AND _mchb~lgort IN @s_lgort
                                                     AND _mchb~charg IN @s_charg
                                                     AND _mch1~hsdat IN @s_hsdat
                                                     AND _mch1~vfdat IN @s_vfdat.

    IF lt_stock_dtl IS INITIAL.
      MESSAGE 'Record Not Found' TYPE 'E'.
    ELSE.
      MESSAGE 'Stock record Retrived Successfully' TYPE 'S'.
    ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form prepare_stock_data
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM prepare_stock_data .

  CLEAR : ls_final, lt_final.
  LOOP AT lt_stock_dtl INTO ls_stock_dtl.

    ls_final-matnr = ls_stock_dtl-matnr.
    ls_final-maktx = ls_stock_dtl-maktx.
    ls_final-matkl = ls_stock_dtl-matkl.
    ls_final-charg = ls_stock_dtl-charg.
    ls_final-werks = ls_stock_dtl-werks.
    ls_final-name1 = ls_stock_dtl-name1.
    ls_final-lgort = ls_stock_dtl-lgort.
    ls_final-lgobe = ls_stock_dtl-lgobe.
    ls_final-hsdat = ls_stock_dtl-hsdat.
    ls_final-vfdat = ls_stock_dtl-vfdat.
    ls_final-labst = ls_stock_dtl-clabs.
    ls_final-insme = ls_stock_dtl-cinsm.
    ls_final-speme = ls_stock_dtl-cspem.
    ls_final-meins = ls_stock_dtl-meins.
    APPEND ls_final TO lt_final.

  ENDLOOP.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form calculations
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM calculations.

  DATA : lv_date TYPE sy-datum.
  lv_date = sy-datum.

  LOOP AT lt_final INTO ls_final.

    "Calculate total Stock
    ls_final-total_stock = ls_final-labst + ls_final-insme + ls_final-speme.

    "Calculate stock Age
    IF ls_final-hsdat IS NOT INITIAL.
      ls_final-stock_age = lv_date - ls_final-hsdat.
    ELSE.
      CLEAR ls_final-stock_age.
    ENDIF.

    "Calculate remaining shelf life
    IF ls_final-vfdat IS NOT INITIAL.
      ls_final-remain_days = ls_final-vfdat - lv_date.
    ELSE.
      CLEAR ls_final-remain_days.
    ENDIF.

    MODIFY lt_final FROM ls_final.
  ENDLOOP.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form Stock_Status
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM stock_status .

  LOOP AT lt_final INTO ls_final.

    "Stock Status Determination
    IF ls_final-vfdat IS NOT INITIAL.
      IF ls_final-remain_days < 0.
        ls_final-stock_status = 'Expired'.
      ELSEIF ls_final-remain_days <= 90.
        ls_final-stock_status = 'Expired Warning'.
      ELSE.
        ls_final-stock_status = 'Good'.
      ENDIF.
    ELSE.
      CLEAR ls_final-stock_status.
    ENDIF.

    "Traffic Light
    CLEAR ls_final-traffic_light.
    CASE ls_final-stock_status.
      WHEN 'Expired'.
        ls_final-traffic_light = icon_red_light.
      WHEN 'Expired Warning'.
        ls_final-traffic_light = icon_yellow_light.
      WHEN 'Good'.
        ls_final-traffic_light = icon_green_light.
    ENDCASE.

    "Remarks Determination
    IF ls_final-total_stock = 0.
      ls_final-remarks = 'No Stock'.
    ELSEIF ls_final-remain_days < 0.
      ls_final-remarks = 'Expired Stock'.
    ELSEIF ls_final-remain_days <= 30 AND ls_final-vfdat IS NOT INITIAL.
      ls_final-remarks = 'Priority Transfer'.
    ELSEIF ls_final-speme > 0.
      ls_final-remarks = 'Blocked Stock'.
    ELSE.
      ls_final-remarks = 'Normal Stock'.
    ENDIF.

    MODIFY lt_final FROM ls_final.
  ENDLOOP.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form filter_stock_type
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM filter_stock_type .

  IF p_avail = abap_true.
    DELETE lt_final WHERE labst <= 0.
  ELSEIF p_block = abap_true.
    DELETE lt_final WHERE speme <= 0.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form filter_expired_cbox
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM filter_expired_cbox .

  IF p_onlyex = abap_true.                                        "display only expired stock
    DELETE lt_final WHERE stock_status <> 'Expired'.
  ELSEIF p_exp IS INITIAL.                                        "if INITIAL delete the expired record
    DELETE lt_final WHERE stock_status = 'Expired'.
  ENDIF.

  IF p_stock = abap_true.                                       "display records if stock aboe zero
    DELETE lt_final WHERE total_stock <= 0.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form generate_serial_number
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM generate_serial_number .

  DATA : lv_Sr_no TYPE i.
  lv_sr_no = 0.

  SORT lt_final BY werks ASCENDING
                   matnr ASCENDING.

  LOOP AT lt_final INTO ls_final.
    lv_sr_no = lv_sr_no + 1.

    ls_final-Sr_no = lv_sr_no.

    MODIFY lt_final FROM ls_final.
  ENDLOOP.

ENDFORM.
