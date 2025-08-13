
# Version:1.0 MMMC View Definition File
# Do Not Remove Above Line
create_rc_corner -name RC_BEST -cap_table {./cap_table/cap_table_rvt/rcmin_extended.CapTbl} -preRoute_res {1.0} -preRoute_cap {1.0} -preRoute_clkres {0.0} -preRoute_clkcap {0.0}  -postRoute_res {1.0} -postRoute_cap {1.0} -postRoute_xcap {1.0} -postRoute_clkres {0.0} -postRoute_clkcap {0.0}

create_rc_corner -name RC_WORST -cap_table {./cap_table/cap_table_rvt/rcmax_extended.CapTbl} -preRoute_res {1.0} -preRoute_cap {1.0} -preRoute_clkres {0.0} -preRoute_clkcap {0.0}  -postRoute_res {1.0} -postRoute_cap {1.0} -postRoute_xcap {1.0} -postRoute_clkres {0.0} -postRoute_clkcap {0.0}

create_library_set -name MAX_TIMING -timing [list /home/vlsi54_local/UMC65_req/inline/synopsys/uk65lscllmvbbr_108c125_wc.lib /home/vlsi54_local/UMC65_req/inline/synopsys/u065gioll25mvir_25_wc.lib]
create_library_set -name MIN_TIMING -timing [list /home/vlsi54_local/UMC65_req/inline/synopsys/uk65lscllmvbbr_132c-40_bc.lib  /home/vlsi54_local/UMC65_req/inline/synopsys/u065gioll25mvir_25_bc.lib]

create_constraint_mode -name CONSTRAINTS. -sdc_files "./constraints_ee_1_chip.sdc"
create_delay_corner -name MIN_DELAY -library_set {MIN_TIMING} -rc_corner {RC_BEST}
create_delay_corner -name MAX_DELAY -library_set {MAX_TIMING} -rc_corner {RC_WORST}
create_analysis_view -name BEST_CASE -constraint_mode {CONSTRAINTS.} -delay_corner {MIN_DELAY}
create_analysis_view -name WORST_CASE -constraint_mode {CONSTRAINTS.} -delay_corner {MAX_DELAY}
set_analysis_view -setup {WORST_CASE} -hold {BEST_CASE}

