; src/gfx_engine.i - Wspolny modul HAL 640x480 NON-INTERLACED AGA (v2.0)
CUSTOM      equ $dff000
INTENA      equ $09a
INTREQR     equ $01e
INTREQ      equ $09c
DMACON      equ $096
CIAAPRA     equ $bfe001

sys_takeover:
        movem.l d1-d7/a0-a6,-(sp)
        move.l  #$00039024,scr_disp_id

        move.l  vec_ipc_active_ptr,d0
        beq.s   .open_own_scr
        move.l  d0,a0
        move.w  IPC_FLAGS(a0),d1
        btst    #0,d1                   ; IPC_F_EMBEDDED
        beq.s   .open_own_scr

        move.l  IPC_BPL0_PTR(a0),d0
        beq.s   .open_own_scr
        move.l  d0,sb_buf0
        move.l  IPC_BPL1_PTR(a0),sb_buf1
        move.w  IPC_ACTIVE_BUF(a0),cur_sb_idx
        move.b  #1,hal_is_embedded
        bra.w   .ok_ret

.open_own_scr:
        clr.b   hal_is_embedded
        move.l  4.w,a6

        lea     gfx_name(pc),a1
        moveq   #39,d0
        jsr     -552(a6)
        move.l  d0,gfx_base
        beq.w   .fail

        move.l  d0,a6
        moveq   #15,d0                  ; SETCHIPREV_AA
        jsr     -888(a6)

        move.l  4.w,a6
        lea     int_name(pc),a1
        moveq   #39,d0
        jsr     -552(a6)
        move.l  d0,int_base
        beq.w   .fail

        move.l  int_base(pc),a6
        jsr     -78(a6)                 ; CloseWorkBench() -> zamyka ekran Workbencha w tle!
        sub.l   a0,a0
        lea     scr_tags(pc),a1
        jsr     -612(a6)
        move.l  d0,scr_ptr
        bne.s   .scr_ok

        move.l  #$00008004,scr_disp_id
        sub.l   a0,a0
        lea     scr_tags(pc),a1
        jsr     -612(a6)
        move.l  d0,scr_ptr
        beq.w   .fail

        move.l  scr_ptr(pc),a0
        lea     44(a0),a1
        move.l  36(a1),a2
        clr.w   10(a2)
        jsr     -378(a6)
        jsr     -390(a6)
.scr_ok:
        move.l  scr_ptr(pc),a0
        clr.b   30(a0)
        move.l  scr_ptr(pc),a0
        clr.b   30(a0)
        move.l  int_base(pc),a6
        jsr     -210(a6)                ; OpenWorkBench() przy wyjsciu
        move.l  scr_ptr(pc),a0
        sub.l   a1,a1
        moveq   #1,d0
        jsr     -768(a6)
        move.l  d0,sb_buf0
        beq.w   .fail_cleanup

        move.l  scr_ptr(pc),a0
        sub.l   a1,a1
        moveq   #0,d0
        jsr     -768(a6)
        move.l  d0,sb_buf1
        beq.w   .fail_cleanup

        move.l  d0,a0
        move.l  (a0),a2
        lea     8(a2),a2
        lea     draw_bpl1(pc),a4
        moveq   #7,d1
.gp_lp: move.l  (a2)+,(a4)+
        dbf     d1,.gp_lp
        move.w  #1,cur_sb_idx

        move.l  vec_ipc_active_ptr,d0
        beq.s   .no_ipc_fill
        move.l  d0,a0
        move.l  sb_buf0(pc),IPC_BPL0_PTR(a0)
        move.l  sb_buf1(pc),IPC_BPL1_PTR(a0)
        move.w  #1,IPC_ACTIVE_BUF(a0)
.no_ipc_fill:
        move.l  vec_ipc_active_ptr,d0
        beq.s   .pal_skip_vec
        move.l  d0,a2
        move.l  IPC_PAL_PTR(a2),d1
        beq.s   .pal_skip_vec
        move.l  scr_ptr(pc),a0
        lea     44(a0),a0
        move.l  d1,a1
        move.l  gfx_base(pc),a6
        jsr     -882(a6)
.pal_skip_vec:
        move.l  int_base(pc),a6
        move.l  scr_ptr(pc),a0
        jsr     -252(a6)                ; ScreenToFront(scr_ptr)
        jsr     -390(a6)                ; RethinkDisplay() -> odswieza Copperliste ekranu!
        move.w  #$0020,$dff096
        move.w  #$0008,$dff09a          ; wylacz PORTS IRQ dla Intuition (0 przesuwania ekranu LPM!)

        move.l  4.w,a6
        jsr     -132(a6)                ; Exec Forbid() -> blokuje Intuition/Kickstart przed sciaganiem ekranu!
        moveq   #5,d0
        lea     vbl_int_node(pc),a1
        jsr     -168(a6)
        move.b  #1,vbl_srv_on

.ok_ret:
        movem.l (sp)+,d1-d7/a0-a6
        moveq   #1,d0
        rts

.fail_cleanup:
        bsr.s   sys_restore
.fail:
        movem.l (sp)+,d1-d7/a0-a6
        moveq   #0,d0
        rts

sys_restore:
        movem.l d0-d7/a0-a6,-(sp)
        tst.b   hal_is_embedded
        bne.w   .done_rst
        move.l  4.w,a6
        move.l  4.w,a6
        move.w  #$c008,$dff09a          ; przywroc PORTS IRQ
        jsr     -138(a6)                ; Exec Permit() przy zamykaniu gry
        tst.b   vbl_srv_on
        beq.s   .no_vs
        move.l  4.w,a6
        moveq   #5,d0
        lea     vbl_int_node(pc),a1
        jsr     -174(a6)
        clr.b   vbl_srv_on
.no_vs: move.w  #$8020,$dff096
        move.l  int_base(pc),a6
        move.l  sb_buf1(pc),d0
        beq.s   .f_sb0
        move.l  scr_ptr(pc),a0
        move.l  d0,a1
        jsr     -774(a6)
        clr.l   sb_buf1
.f_sb0: move.l  sb_buf0(pc),d0
        beq.s   .f_sc
        move.l  scr_ptr(pc),a0
        move.l  d0,a1
        jsr     -774(a6)
        clr.l   sb_buf0
.f_sc:  move.l  scr_ptr(pc),d0
        beq.s   .no_sc
        move.l  d0,a0
        move.l  int_base(pc),a6
        jsr     -66(a6)
        clr.l   scr_ptr
.no_sc: move.l  gfx_base(pc),d0
        beq.s   .no_gf
        move.l  d0,a1
        move.l  4.w,a6
        jsr     -414(a6)
        clr.l   gfx_base
.no_gf: move.l  int_base(pc),d0
        beq.s   .no_in
        move.l  d0,a1
        move.l  4.w,a6
        jsr     -414(a6)
        clr.l   int_base
.no_in:
.done_rst:
        movem.l (sp)+,d0-d7/a0-a6
        rts

wait_vbl:
        movem.l d0-d1/a0-a2/a6,-(sp)
        tst.b   swap_ready
        beq.s   .wv_t
        clr.b   swap_ready
        move.l  sb_buf0(pc),a1
        tst.w   cur_sb_idx
        beq.s   .sb_ok
        move.l  sb_buf1(pc),a1
.sb_ok: move.l  scr_ptr(pc),a0
        move.l  int_base(pc),a6
        jsr     -780(a6)
        eor.w   #1,cur_sb_idx
        move.l  sb_buf0(pc),a0
        tst.w   cur_sb_idx
        beq.s   .dr_ok
        move.l  sb_buf1(pc),a0
.dr_ok: move.l  (a0),a2
        lea     8(a2),a2
        lea     draw_bpl1(pc),a4
        moveq   #7,d1
.sw_p:  move.l  (a2)+,(a4)+
        dbf     d1,.sw_p
.wv_t:  move.w  #$0020,$dff096
        clr.l   $dff140
        clr.l   $dff142
        clr.l   $dff142
        move.l  gfx_base(pc),a6
        jsr     -270(a6)
        addq.l  #1,vbl_tick
        movem.l (sp)+,d0-d1/a0-a2/a6
        rts

swap_buffers:
        rts

        cnop    0,4
vbl_tick:        dc.l 0
vbr_base:        dc.l 0
swap_ready:      dc.b 0
hal_is_embedded: dc.b 0
old_acti_view:   dc.l 0
int_base:        dc.l 0
gfx_base:        dc.l 0
scr_ptr:         dc.l 0
sb_buf0:         dc.l 0
sb_buf1:         dc.l 0
cur_sb_idx:      dc.w 0
int_name:        dc.b "intuition.library",0
gfx_name:        dc.b "graphics.library",0
        cnop    0,4

scr_tags:
        dc.l    $80000023,640
        dc.l    $80000024,480
        dc.l    $80000025
scr_depth_val:
        dc.l    8
        dc.l    $8000002d,$000f
        dc.l    $80000032
scr_disp_id:
        dc.l    $00039024
        dc.l    $8000003e,0
        dc.l    $8000003f,1
        dc.l    $80000038,1
        dc.l    $80000039,0
        dc.l    $8000003a,0
        dc.l    $8000003b,1
        dc.l    $80000034,0
        dc.l    $8000003c,1
        dc.l    0,0
vbl_int_node:
        dc.l    0,0
        dc.b    2,0
        dc.l    vbl_srv_name
        dc.l    0
        dc.l    vbl_music_server
vbl_srv_name:
        dc.b    "Vec3D_MOD_50Hz",0
vbl_srv_on:
        dc.b    0,0
        even
vbl_music_server:
        movem.l d0-d7/a0-a6,-(sp)
        move.w  #$0020,$dff096
        bsr.w   pt_music
        movem.l (sp)+,d0-d7/a0-a6
        moveq   #0,d0
        rts

        even

load_aga_256_palette:
        movem.l d0-d2/a0-a2/a6,-(sp)
        tst.l   scr_ptr
        beq.s   .pal_dn
        lea     rgb32_dyn_buf,a1
        move.w  #256,(a1)+
        clr.w   (a1)+
        move.w  #255,d0
.pl_lp: moveq   #0,d1
        move.b  (a0)+,d1
        move.l  d1,d2
        lsl.l   #8,d2
        or.l    d2,d1
        move.l  d1,d2
        swap    d2
        or.l    d2,d1
        move.l  d1,(a1)+
        moveq   #0,d1
        move.b  (a0)+,d1
        move.l  d1,d2
        lsl.l   #8,d2
        or.l    d2,d1
        move.l  d1,d2
        swap    d2
        or.l    d2,d1
        move.l  d1,(a1)+
        moveq   #0,d1
        move.b  (a0)+,d1
        move.l  d1,d2
        lsl.l   #8,d2
        or.l    d2,d1
        move.l  d1,d2
        swap    d2
        or.l    d2,d1
        move.l  d1,(a1)+
        dbf     d0,.pl_lp
        clr.l   (a1)+
        move.l  scr_ptr(pc),a0
        lea     44(a0),a0
        lea     rgb32_dyn_buf,a1
        move.l  gfx_base(pc),a6
        jsr     -882(a6)
.pal_dn:
        movem.l (sp)+,d0-d2/a0-a2/a6
        rts

        cnop    0,4
rgb32_dyn_buf:  ds.l 1+(256*3)+1
