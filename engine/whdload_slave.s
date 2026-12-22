	include	"whdload.i"
	section	code,code
ws:	SLAVE_HEADER
	dc.w	17
	dc.w	WHDLF_NoError|WHDLF_Req68020|WHDLF_ReqAGA|WHDLF_ClearMem
	dc.l	$00200000
	dc.l	0
	dc.w	_start-ws
	dc.w	0
	dc.w	0
	dc.b	0
	dc.b	$59
ws_exp:	dc.l	$00800000
	dc.w	_n-ws,_c-ws,_i-ws
	dc.w	_kick-ws
	dc.l	$00080000
	dc.w	$ffff
	dc.w	0
_n:	dc.b	"Astral Frontier: OpenSpace AGA",0
_c:	dc.b	"malek69 & Gemini AI (2026)",0
_i:	dc.b	"AGA 640x480 256-Color 3D Space Combat + 28kHz Paula Audio",0
_e:	dc.b	"AstralFrontier",0
_kick:	dc.w	$ffff,_kname-ws,0
_kname:	dc.b	"40068.A1200",0
	even
rl:	dc.l	0
_start:	lea	rl(pc),a1
	move.l	a0,(a1)
	move.l	a0,a2
	move.l	ws_exp(pc),a3
	lea	_e(pc),a0
	move.l	a3,a1
	jsr	(resload_LoadFile,a2)
	move.l	a3,a0
	clr.l	-(a7)
	move.l	#$00080000,-(a7)
	pea	WHDLTAG_CHIPPTR
	pea	8.w
	pea	WHDLTAG_ALIGN
	move.l	a7,a1
	jsr	(resload_Relocate,a2)
	add.w	#20,a7
	jsr	(resload_FlushCache,a2)
	jsr	(a3)
	pea	TDREASON_OK.w
	move.l	rl(pc),a0
	jmp	(resload_Abort,a0)
	end
