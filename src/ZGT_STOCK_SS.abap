*&---------------------------------------------------------------------*
*& Include          ZGT_STOCK_SS
*&---------------------------------------------------------------------*

SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE text-001.
  SELECT-OPTIONS : s_werks FOR mchb-werks,
                   s_matnr FOR mchb-matnr,
                   s_lgort FOR mchb-lgort,
                   s_charg FOR mchb-charg,
                   s_hsdat FOR mch1-hsdat,
                   s_vfdat FOR mch1-vfdat.
SELECTION-SCREEN END OF BLOCK b1.

SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE text-002.
  PARAMETERS : p_avail RADIOBUTTON GROUP grp1 DEFAULT 'X',
               p_block RADIOBUTTON GROUP grp1,
               p_all   RADIOBUTTON GROUP grp1.
SELECTION-SCREEN END OF BLOCK b2.

SELECTION-SCREEN BEGIN OF BLOCK b3 WITH FRAME TITLE text-003.
  PARAMETERS : p_exp AS CHECKBOX DEFAULT space,            "Include expired records
               p_onlyex AS CHECKBOX DEFAULT space,
               p_stock AS CHECKBOX DEFAULT space.
SELECTION-SCREEN END OF BLOCK b3.
