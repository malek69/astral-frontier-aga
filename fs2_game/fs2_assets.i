draw_bpl2:      dc.l 0
draw_bpl3:      dc.l 0
draw_bpl4:      dc.l 0
draw_bpl5:      dc.l 0
draw_bpl6:      dc.l 0
draw_bpl7:      dc.l 0
draw_bpl8:      dc.l 0
disp_bpl1:      dc.l 0
disp_bpl2:      dc.l 0
disp_bpl3:      dc.l 0
disp_bpl4:      dc.l 0
disp_bpl5:      dc.l 0
disp_bpl6:      dc.l 0
disp_bpl7:      dc.l 0
disp_bpl8:      dc.l 0
cop_bpl1_ptr:   dc.l 0
cop_bpl2_ptr:   dc.l 0
cop_bpl3_ptr:   dc.l 0
cop_bpl4_ptr:   dc.l 0
cop_bpl5_ptr:   dc.l 0
cop_bpl6_ptr:   dc.l 0
cop_bpl7_ptr:   dc.l 0
cop_bpl8_ptr:   dc.l 0
copper_ptr:     dc.l 0

    section rom_p,data_p
    even
    cnop    0,4
uv_tex_bank:    incbin "fs2_texbank.bin"
    even
aga_pal256:     incbin "fs2_pal256_rgb24.bin"
    even
    include "fs2_models.i"
    include "fs2_campaign_vp.i"
    include "fs2_sintab10.i"
    include "fs2_audio.i"
    include "fs2_texgen.i"

    section sintab_p,data_p
    even
sin_tab:
    dc.w 0,6,13,19,25,31,38,44,50,56,62,68,74,80,86,92
    dc.w 98,104,109,115,121,126,132,137,142,147,152,157,162,167,172,177
    dc.w 181,185,190,194,198,202,206,209,213,216,220,223,226,229,231,234
    dc.w 237,239,241,243,245,247,248,250,251,252,253,254,255,255,256,256
    dc.w 256,256,256,255,255,254,253,252,251,250,248,247,245,243,241,239
    dc.w 237,234,231,229,226,223,220,216,213,209,206,202,198,194,190,185
    dc.w 181,177,172,167,162,157,152,147,142,137,132,126,121,115,109,104
    dc.w 98,92,86,80,74,68,62,56,50,44,38,31,25,19,13,6
    dc.w 0,-6,-13,-19,-25,-31,-38,-44,-50,-56,-62,-68,-74,-80,-86,-92
    dc.w -98,-104,-109,-115,-121,-126,-132,-137,-142,-147,-152,-157,-162,-167,-172,-177
    dc.w -181,-185,-190,-194,-198,-202,-206,-209,-213,-216,-220,-223,-226,-229,-231,-234
    dc.w -237,-239,-241,-243,-245,-247,-248,-250,-251,-252,-253,-254,-255,-255,-256,-256
    dc.w -256,-256,-256,-255,-255,-254,-253,-252,-251,-250,-248,-247,-245,-243,-241,-239
    dc.w -237,-234,-231,-229,-226,-223,-220,-216,-213,-209,-206,-202,-198,-194,-190,-185
    dc.w -181,-177,-172,-167,-162,-157,-152,-147,-142,-137,-132,-126,-121,-115,-109,-104
    dc.w -98,-92,-86,-80,-74,-68,-62,-56,-50,-44,-38,-31,-25,-19,-13,-6
    dc.w 0,6,13,19,25,31,38,44,50,56,62,68,74,80,86,92
    dc.w 98,104,109,115,121,126,132,137,142,147,152,157,162,167,172,177
    dc.w 181,185,190,194,198,202,206,209,213,216,220,223,226,229,231,234
    dc.w 237,239,241,243,245,247,248,250,251,252,253,254,255,255,256,256

    section ipc_p,data_p
    even
fs2_briefing_ipc:
    dc.l    IPC_MAGIC_ID
    dc.w    IPC_MODE_COLOR
    dc.w    3
    dc.l    fluke_frame_table
    dc.w    150
    dc.l    fluke_pal256
    dc.l    0
    dc.w    1
    dc.l    cue_table
    dc.l    cue_texts
    dc.l    1200
    dc.l    0
    ds.b    24
    include "cutscene_export.i"

    section chip_mod,data_p
    even
fs2_music_mute: dc.b 0,0
        even
; mod_data zastapione 14-bitowym streamerem ADPCM

    section fastram_bss,data_p
    even
chunky_buf:     ds.b 640*480
edge_buf:       ds.b 256*8
scroll_font:    ds.b 1024
ptrail_pool:        ds.b 1024
fs2_disk_mis_buf:   ds.b 4096
fs2_disk_msh6_buf:  ds.b 32768
fs2_disk_msh7_buf:  ds.b 32768
fs2_hp_station_buf: ds.b 16384
fs2_hp_artemis_buf: ds.b 20480
fs2_hp_viper_buf:   ds.b 12288
fs2_disk_mus_buf:   ds.b 1250000
