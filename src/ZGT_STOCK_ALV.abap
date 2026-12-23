*&---------------------------------------------------------------------*
*& Include          ZGT_STOCK_ALV
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Form display_alv
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM display_alv.

  CLEAR : gt_fieldcat.
  CLEAR :gs_fieldcat.
  gs_fieldcat-fieldname = 'SR_NO'.
  gs_fieldcat-seltext_m = 'Serial No'.
  gs_fieldcat-key       = 'X'.
  APPEND gs_fieldcat TO gt_fieldcat.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'MATNR'.
  gs_fieldcat-seltext_m = 'Material'.
  gs_fieldcat-hotspot   = abap_true.
  APPEND gs_fieldcat TO gt_fieldcat.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'MAKTX'.
  gs_fieldcat-seltext_m = 'Material Description'.
  APPEND gs_fieldcat TO gt_fieldcat.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'MATKL'.
  gs_fieldcat-seltext_m = 'Material Group'.
  APPEND gs_fieldcat TO gt_fieldcat.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'CHARG'.
  gs_fieldcat-seltext_m = 'Batch'.
  APPEND gs_fieldcat TO gt_fieldcat.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'WERKS'.
  gs_fieldcat-seltext_m = 'Plant'.
  APPEND gs_fieldcat TO gt_fieldcat.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'NAME1'.
  gs_fieldcat-seltext_m = 'Plant Name'.
  APPEND gs_fieldcat TO gt_fieldcat.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'LGORT'.
  gs_fieldcat-seltext_m = 'Storage Location'.
  APPEND gs_fieldcat TO gt_fieldcat.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'LGOBE'.
  gs_fieldcat-seltext_m = 'Storage Location Desc'.
  APPEND gs_fieldcat TO gt_fieldcat.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'HSDAT'.
  gs_fieldcat-seltext_m = 'Manufacturing Date'.
  APPEND gs_fieldcat TO gt_fieldcat.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'VFDAT'.
  gs_fieldcat-seltext_m = 'Expiry Date'.
  APPEND gs_fieldcat TO gt_fieldcat.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'LABST'.
  gs_fieldcat-seltext_m = 'Unrestricted Stock'.
  gs_fieldcat-do_sum    = abap_true.
  APPEND gs_fieldcat TO gt_fieldcat.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'INSME'.
  gs_fieldcat-seltext_m = 'Quality Inspection Stock'.
  gs_fieldcat-do_sum    = abap_true.
  APPEND gs_fieldcat TO gt_fieldcat.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'SPEME'.
  gs_fieldcat-seltext_m = 'Blocked Stock'.
  gs_fieldcat-do_sum    = abap_true.
  APPEND gs_fieldcat TO gt_fieldcat.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'TOTAL_STOCK'.
  gs_fieldcat-seltext_m = 'Total Stock'.
  gs_fieldcat-do_sum    = abap_true.
  APPEND gs_fieldcat TO gt_fieldcat.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'MEINS'.
  gs_fieldcat-seltext_m = 'Base Unit'.
  APPEND gs_fieldcat TO gt_fieldcat.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'STOCK_AGE'.
  gs_fieldcat-seltext_m = 'Stock Age (Days)'.
  APPEND gs_fieldcat TO gt_fieldcat.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'REMAIN_DAYS'.
  gs_fieldcat-seltext_m = 'Remaining Days'.
  APPEND gs_fieldcat TO gt_fieldcat.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'TRAFFIC_LIGHT'.
  gs_fieldcat-seltext_m = 'Indicator'.
  gs_fieldcat-icon      = abap_true.
  APPEND gs_fieldcat TO gt_fieldcat.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'STOCK_STATUS'.
  gs_fieldcat-seltext_m = 'Stock Status'.
  APPEND gs_fieldcat TO gt_fieldcat.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = 'REMARKS'.
  gs_fieldcat-seltext_m = 'Remarks'.
  APPEND gs_fieldcat TO gt_fieldcat.

  PERFORM build_sort.
  lv_layout-zebra = abap_true.
  lv_layout-colwidth_optimize = abap_true.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      i_callback_program = sy-cprog            " Name of the calling program         " Set EXIT routine to status
      i_callback_user_command  = 'USER_COMMAND'            " EXIT routine for command handling
      is_layout          = lv_layout                 " List layout specifications
      it_fieldcat        = gt_fieldcat                 " Field catalog with field descriptions
      it_sort            = gt_sort
    TABLES
      t_outtab           = lt_final                 " Table with data to be displayed
    EXCEPTIONS
      program_error      = 1                " Program errors
      OTHERS             = 2.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
      WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.

FORM build_sort.
  clear gt_sort.
  CLEAR gs_sort.
  gs_sort-spos   = 1.
  gs_sort-fieldname = 'WERKS'.
  gs_sort-up        = abap_true.
  gs_sort-subtot    = abap_true.          "Plant wise subtotal
  APPEND gs_sort TO gt_sort.

  CLEAR gs_sort.
  gs_sort-spos  = 2.
  gs_sort-fieldname = 'MATNR'.
  gs_sort-up        = abap_true.
  APPEND gs_sort TO gt_sort.
ENDFORM.

FORM USER_COMMAND USING r_ucomm LIKE sy-ucomm
                        rs_selfield TYPE slis_selfield.
  IF r_ucomm = '&IC1'.
    READ TABLE lt_final INTO ls_final INDEX rs_selfield-tabindex.
    IF sy-subrc EQ 0.
      SET PARAMETER ID 'MAT' FIELD ls_final-matnr.

      CALL TRANSACTION 'MM01' AND SKIP FIRST SCREEN.
    ENDIF.
  ENDIF.
ENDFORM.
