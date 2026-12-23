*&---------------------------------------------------------------------*
*& Include          ZGT_STOCK_TOP
*&---------------------------------------------------------------------*
TABLES :MCHB,MCH1.
TYPE-POOLS: icon.

TYPES : BEGIN OF ty_stock_dtl,
          matnr TYPE mchb-matnr,
          maktx TYPE makt-maktx,
          werks TYPE mchb-werks,
          lgort TYPE mchb-lgort,
          charg TYPE mchb-charg,
          clabs TYPE mchb-clabs,
          cinsm TYPE mchb-cinsm,
          cspem TYPE mchb-cspem,
          matkl TYPE mara-matkl,
          meins TYPE mara-meins,
          name1 TYPE T001W-name1,
          lgobe TYPE T001L-lgobe,
          hsdat TYPE mch1-hsdat,
          vfdat TYPE mch1-vfdat,
        END OF ty_stock_dtl.

TYPES : BEGIN OF ty_final,
          sr_no TYPE i,
          matnr TYPE mchb-matnr,
          maktx TYPE makt-maktx,
          matkl TYPE mara-matkl,
          charg TYPE mchb-charg,
          werks TYPE mchb-werks,
          name1 TYPE T001W-name1,
          lgort TYPE mchb-lgort,
          lgobe TYPE T001L-lgobe,
          hsdat TYPE mch1-hsdat,
          vfdat TYPE mch1-vfdat,
          labst TYPE mchb-clabs,
          insme TYPE mchb-cinsm,
          speme TYPE mchb-cspem,

          total_stock TYPE i,
          meins       TYPE mara-meins,
          stock_age   TYPE i,
          remain_days TYPE i,
          stock_status TYPE char20,
          traffic_light TYPE icon_d,
          remarks      TYPE char20,
        END OF ty_final.


DATA : lt_stock_dtl TYPE STANDARD TABLE OF ty_stock_dtl,
       ls_stock_dtl TYPE ty_stock_dtl,
       lt_final     TYPE STANDARD TABLE OF ty_final,
       ls_final     TYPE ty_final.

DATA : gt_fieldcat TYPE SLIS_T_FIELDCAT_ALV,
       gs_fieldcat TYPE SLIS_FIELDCAT_ALV,
       lv_layout   TYPE SLIS_LAYOUT_ALV.

DATA : gt_sort TYPE slis_t_sortinfo_alv,
       gs_sort TYPE slis_sortinfo_alv.
