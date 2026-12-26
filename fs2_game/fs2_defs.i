        section fs2_defs_data,data_p
        even
in_space_mode:      dc.b 1
ship_throttle:      dc.b 2
boost_held:         dc.b 0
fire_held:          dc.b 0
target_locked:      dc.b 0
player_role:        dc.b 0
target_aim_x:       dc.w 160
target_aim_y:       dc.w 116
player_shield:      dc.w 100
player_hull:        dc.w 100
fuel_level:         dc.w 100
cargo_count:        dc.w 0
dock_in_zone:       dc.b 0,0
dock_progress:      dc.w 0
terraform_pct:      dc.w 0
colony_credits:     dc.l 0
        even
flare_enabled:      dc.b 0
grid_enabled:       dc.b 0
mirror_enabled:     dc.b 0
shadows_enabled:    dc.b 0
        even
vec_frame_table:    dc.l 0,0
scene_timeline_table:   dc.l 0,0,0,0
vec3d_clear_zbuf_fast:  jmp clear_zbuffer_v2
vec3d_spawn_particles:  rts
exo_hud_str:    rts
        even
exo_bases:      dcb.b 8*6,$ff
exo_crystals:   dcb.b 8*6,$ff
exo_anomalies:  dcb.b 8*6,$ff
exo_drones:     dcb.b 8*6,$ff
        section code,code
        even
exo_hud_chr:    rts
        section fs2_defs_data,data_p
        even
current_system: dc.b 0,0

cine_active: dc.b 0,0
cam_yaw: dc.w 0
        section code,code
