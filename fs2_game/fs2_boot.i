fs2_preload_disk_screens:
        movem.l d0-d7/a0-a6,-(sp)
        move.l  4.w,a6
        lea     fs2_dos_name(pc),a1
        moveq   #0,d0
        jsr     -552(a6)                ; OpenLibrary("dos.library", 0)
        tst.l   d0
        beq.w   .pd_dn
        move.l  d0,a6                   ; a6 = DOSBase

        lea     fs2_fn_hall(pc),a0
        lea     chunky_buf,a1
        bsr.s   .read_one

        lea     fs2_fn_cmd(pc),a0
        lea     chunky_buf,a1
        bsr.s   .read_one

        lea     fs2_fn_brief(pc),a0
        lea     chunky_buf,a1
        bsr.s   .read_one

        lea     fs2_fn_win(pc),a0
        lea     chunky_buf,a1
        bsr.s   .read_one

        lea     fs2_fn_intel(pc),a0
        lea     chunky_buf,a1
        bsr.s   .read_one

        lea     fs2_fn_neb(pc),a0
        lea     chunky_buf,a1
        move.l  #65536,d5
        bsr.s   .read_sz

        move.l  a6,a1
        move.l  4.w,a6
        jsr     -414(a6)                ; CloseLibrary()
.pd_dn: movem.l (sp)+,d0-d7/a0-a6
        rts

.read_one:
        move.l  #81920,d5
.read_sz:
        movem.l d1-d4/a0-a1,-(sp)
        move.l  a1,d4                   ; docelowy bufor Fast RAM
        move.l  a0,d1                   ; nazwa pliku data/*.raw
        move.l  #1005,d2                ; MODE_OLDFILE
        jsr     -30(a6)                 ; Open()
        move.l  d0,d3                   ; fh
        beq.s   .ro_dn
        move.l  d3,d1
        move.l  d4,d2
        move.l  d5,d3                   ; rozmiar w bajtach
        move.l  d0,-(sp)
        jsr     -42(a6)                 ; Read()
        move.l  (sp)+,d1
        jsr     -36(a6)                 ; Close()
.ro_dn: movem.l (sp)+,d1-d4/a0-a1
        rts

fs2_fn_hall:    dc.b "data/bg_hall.raw",0
fs2_fn_cmd:     dc.b "data/bg_cmd.raw",0
fs2_fn_brief:   dc.b "data/bg_brief.raw",0
fs2_fn_win:     dc.b "data/bg_win.raw",0
fs2_fn_intel:   dc.b "data/bg_intel.raw",0
fs2_fn_neb:     dc.b "data/sky_nebula.raw",0
        even

fs2_load_savegame:
        movem.l d0-d7/a0-a6,-(sp)
        move.l  4.w,a6
        lea     fs2_dos_name(pc),a1
        moveq   #0,d0
        jsr     -552(a6)                ; OpenLibrary("dos.library", 0)
        tst.l   d0
        beq.s   .ls_dn
        move.l  d0,a6                   ; a6 = DOSBase
        move.l  #fs2_save_name,d1
        move.l  #1005,d2                ; MODE_OLDFILE
        jsr     -30(a6)                 ; Open()
        move.l  d0,d4                   ; file handle
        beq.s   .ls_cls_lib
        move.l  d4,d1
        move.l  #fs2_save_buf,d2
        moveq   #16,d3
        jsr     -42(a6)                 ; Read(fh, buf, 16)
        cmp.l   #16,d0
        bne.s   .ls_cls_f
        lea     fs2_save_buf,a0
        cmp.l   #"FS2S",(a0)
        bne.s   .ls_cls_f
        move.w  4(a0),d0
        cmp.w   #29,d0
        bge.s   .ls_k
        move.w  d0,fs2_campaign_mission
.ls_k:  move.w  6(a0),fs2_total_kills
        move.w  8(a0),d0
        and.w   #1,d0
        move.w  d0,fs2_wpn_primary
        move.w  10(a0),d0
        and.w   #1,d0
        move.w  d0,fs2_wpn_secondary
.ls_cls_f:
        move.l  d4,d1
        jsr     -36(a6)                 ; Close()
.ls_cls_lib:
        move.l  a6,a1
        move.l  4.w,a6
        jsr     -414(a6)                ; CloseLibrary()
.ls_dn: movem.l (sp)+,d0-d7/a0-a6
        rts

fs2_write_savegame:
        movem.l d0-d7/a0-a6,-(sp)
        lea     fs2_save_buf,a0
        move.l  #"FS2S",(a0)
        move.w  fs2_campaign_mission,4(a0)
        move.w  fs2_total_kills,6(a0)
        move.w  fs2_wpn_primary,8(a0)
        move.w  fs2_wpn_secondary,10(a0)
        clr.l   12(a0)

        move.l  4.w,a6
        lea     fs2_dos_name(pc),a1
        moveq   #0,d0
        jsr     -552(a6)                ; OpenLibrary("dos.library", 0)
        tst.l   d0
        beq.s   .ws_dn
        move.l  d0,a6
        move.l  #fs2_save_name,d1
        move.l  #1006,d2                ; MODE_NEWFILE
        jsr     -30(a6)                 ; Open()
        move.l  d0,d4
        beq.s   .ws_cls_lib
        move.l  d4,d1
        move.l  #fs2_save_buf,d2
        moveq   #16,d3
        jsr     -48(a6)                 ; Write(fh, buf, 16)
        move.l  d4,d1
        jsr     -36(a6)                 ; Close()
.ws_cls_lib:
        move.l  a6,a1
        move.l  4.w,a6
        jsr     -414(a6)                ; CloseLibrary()
.ws_dn: movem.l (sp)+,d0-d7/a0-a6
        rts

fs2_load_disk_music_buf:
        movem.l d1/a0-a2,-(sp)
        move.l  a1,a2
        move.l  #1600000,d0
        bsr.w   fs2_load_file_dos
        subq.l  #4,d0
        cmp.l   #1024,d0
        ble.s   .ldm_0
        move.l  (a2),d1
        beq.s   .ldm_0
        cmp.l   d0,d1
        ble.s   .ldm_ok
        move.l  d0,d1
.ldm_ok:move.l  d1,d0
        bra.s   .ldm_rt
.ldm_0: moveq   #0,d0
.ldm_rt:movem.l (sp)+,d1/a0-a2
        rts

fs2_select_intro_music:
        clr.l   p14_mus_len
        lea     fs2_mus_intro_fn(pc),a0
        lea     fs2_disk_mus_buf,a1
        bsr.w   fs2_load_disk_music_buf
        tst.l   d0
        beq.s   .sim_dn
        lea     fs2_disk_mus_buf+4,a0
        move.l  a0,p14_mus_base
        move.l  a0,p14_mus_ptr
        clr.l   p14_mus_pos
        move.l  d0,p14_mus_len
.sim_dn:rts

fs2_select_battle_music:
        clr.l   p14_mus_len
        lea     fs2_mus_battle_fn(pc),a0
        lea     fs2_disk_mus_buf,a1
        bsr.w   fs2_load_disk_music_buf
        tst.l   d0
        beq.s   .sbm_dn
        lea     fs2_disk_mus_buf+4,a0
        move.l  a0,p14_mus_base
        move.l  a0,p14_mus_ptr
        clr.l   p14_mus_pos
        move.l  d0,p14_mus_len
.sbm_dn:rts

    section fs2_boot_data,data_p
    even
fs2_intro_mus_len:  dc.l 0
fs2_battle_mus_len: dc.l 0
    section code,code

fs2_load_disk_mission:
        movem.l d0-d2/a0-a1,-(sp)
        and.l   #$ff,d0
        divu.w  #10,d0
        add.b   #'0',d0
        lea     fs2_mis_fname,a0
        move.b  d0,6(a0)
        swap    d0
        add.b   #'0',d0
        move.b  d0,7(a0)
        lea     fs2_disk_mis_buf,a1
        move.l  #4096,d0
        bsr.w   fs2_load_file_dos
        movem.l (sp)+,d0-d2/a0-a1
        rts

fs2_load_file_dos:
        movem.l d1-d7/a0-a6,-(sp)
        move.l  a0,d5
        move.l  a1,d6
        move.l  d0,d7
        moveq   #0,d4
        move.w  #$8008,$dff09a          ; Wlacz PORTS IRQ dla sterownika dysku Amigi (IDE/FDD/WHDLoad)
        move.l  4.w,a6
        ; Bezpiecznie zachowaj stan Forbid() - nie wywoluj Permit() gdy TDNestCnt < 0!
        tst.b   295(a6)                 ; ExecBase->TDNestCnt ($127)
        bmi.s   .lf_no_perm
        jsr     -138(a6)                ; Permit() tylko jesli Forbid() bylo aktywne
.lf_no_perm:
        lea     fs2_dos_name(pc),a1
        moveq   #0,d0
        jsr     -552(a6)
        tst.l   d0
        beq.s   .lf_dn
        move.l  d0,a6
        move.l  d5,d1
        move.l  #1005,d2
        jsr     -30(a6)
        move.l  d0,d5
        beq.s   .lf_clb
        move.l  d5,d1
        move.l  d6,d2
        move.l  d7,d3
        jsr     -42(a6)
        tst.l   d0
        ble.s   .lf_clf
        move.l  d0,d4
.lf_clf:move.l  d5,d1
        jsr     -36(a6)
.lf_clb:move.l  a6,a1
        move.l  4.w,a6
        jsr     -414(a6)
.lf_dn: nop
        move.l  d4,d0
        movem.l (sp)+,d1-d7/a0-a6
        rts


fs2_load_disk_meshes:
        movem.l d0/a0-a1,-(sp)
        lea     fs2_msh6_fn(pc),a0
        lea     fs2_disk_msh6_buf,a1
        move.l  #32768,d0
        bsr.w   fs2_load_file_dos
        lea     fs2_msh7_fn(pc),a0
        lea     fs2_disk_msh7_buf,a1
        move.l  #32768,d0
        bsr.w   fs2_load_file_dos
        lea     fs2_msh8_fn(pc),a0
        lea     fs2_disk_msh8_buf,a1
        move.l  #16384,d0
        bsr.w   fs2_load_file_dos
        movem.l (sp)+,d0/a0-a1
        rts

fs2_msh6_fn:    dc.b "data/shp_6.msh",0
fs2_msh7_fn:    dc.b "data/shp_7.msh",0
fs2_msh8_fn:    dc.b "data/intro_station.msh",0
        even

        section fs2_boot_data,data_p
        even
fs2_mis_fname:      dc.b "data/m00.pak",0
        even
fs2_save_buf:       ds.b 16
        section code,code
        even
fs2_mus_intro_fn:   dc.b "data/mus_intro.adp",0
fs2_mus_battle_fn:  dc.b "data/mus_battle.adp",0
fs2_hp_st_fn:       dc.b "data/hp_station.bin",0
fs2_hp_ar_fn:       dc.b "data/hp_artemis.bin",0
fs2_hp_vp_fn:       dc.b "data/hp_viper.bin",0
        even

fs2_dos_name:   dc.b "dos.library",0
fs2_save_name:  dc.b "fs2_save.dat",0
        even

        include "fs2_intro.i"
    include "fs2_prologue.i"
    include "fs2_story_data.i"

shutdown:
    jsr     sys_restore
    bsr.w   fs2_write_savegame
exit_program:
    movem.l (sp)+,d0-a6
    moveq   #0,d0
    rts

fs2_in_a3_1:      dc.b "SOLARIS AKT III  ALBION",0
fs2_in_a3_2:      dc.b "OSTATNIA BITWA FLOTY FEDERACJI",0
