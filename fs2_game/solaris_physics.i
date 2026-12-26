        section code,code
; ============================================================================
; solaris_physics.i - Cienki adapter na generyczny silnik engine/aura3d_physics.i
;   1. Caly swiat 3D liczy sie w engine/aura3d_physics.i (0% kamery!).
;   2. Warstwa gry dodaje tylko kolizje statku gracza (tylko w trybie misji).
; ============================================================================

solaris_physics_step:
        jmp     a3d_phys_step
