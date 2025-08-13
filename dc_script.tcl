##########################################################################################
## Environment
############################################################################################c

#setting the top-level design for the synthesis
set top_level_design          ee_1_chip
set design $top_level_design
set_svf ee_1_chip.svf

###########################################################################################
### Technology
#############################################################################################

#Setting search path
set_app_var search_path " /home/vlsi54_local/UMC65_req/inline/synopsys"
source -echo -verbose ./tcl_scripts/set_technology.tcl

############################################################################################################
## creating the milkyway physical library for floorplan generation of the design 
#############################################################################################################

source -echo -verbose ./tcl_scripts/create_milkyway_lib.tcl


#############################################################################################################
## Synthesis options
#############################################################################################################

set hdlin_enable_rtldrc_info true
set fsm_auto_inferring TRUE
set hdlin_report_fsm TRUE

#############################################################################################################
## VHDL Files
#############################################################################################################
source -echo -verbose ./tcl_scripts/read_and_analyze_vhdl.tcl

############################################################################################################
## Elaborate, set analysis options..
#############################################################################################################
## building the design and linking it with the standard cells in the liberty files
elaborate  $design -library work
set_verification_top
link


# Dont optimize across SplitGuardInterface Base boundary..

set_boundary_optimization [get_designs *SplitGuardInterfaceBase*] false

current_design $design

################################################################################################
## Timing and other constraints: most constraints are defined in the scenarios FUNC and TEST
## later..
################################################################################################
global clock_pin

set clock_pin CLK
set CLK_name $clock_pin

#grouping the similar types of paths for optimization
group_path -name INREG -from [all_inputs]
group_path -name REGOUT -to [all_outputs]
group_path -name INOUT -from [all_inputs] -to [all_outputs]

##########################################################################################################
## FUNCTIONAL LOGIC 
##
#############################################################################################################
read_sdc {./tcl_scripts/constraints_ee_1_chip.con}
set_max_fanout 20 [get_designs ee_1_chip]

# min-max. functional..
set_operating_conditions -analysis_type on_chip_variation -max uk65lscllmvbbr_108c125_wc -min uk65lscllmvbbr_132c-40_bc -max_library {uk65lscllmvbbr_108c125_wc} -min_library { uk65lscllmvbbr_132c-40_bc}

set_tlu_plus_files -max_tluplus ./tech/pdk/map/G-DF-LOGIC_MIXED_MODE65N-LL_LOW_K_MAP.txt

#set_tlu_plus_files -max_tluplus ./tech/pdk/map/G-DF-LOGIC_MIXED_MODE65N-LL_LOW_K_MAP.txt


#############################################################################################################
## Compile and write the generated netlist
#############################################################################################################
## Important.  Fix the hold times during synthesis itself.  Since we are being
## conservative hold time fixes at synthesis will save an enormous amount of
## time in the backend.
set_fix_hold  [all_clocks]
set_cost_priority -min_delay
check_design

compile_ultra -retime -timing_high_effort_script -no_autoungroup

write -format verilog -hierarchy -output {./mapped_ee_1_chip/ee_1_chip_netlist.v}

############################################################################################################
### Timing, area reports
##############################################################################################################

report_case_analysis
report_net_fanout > fanout.txt
report_power
report_area
report_timing -delay_type max -nets -cap -transition -nworst 2  -max_paths 3
report_timing -delay_type min -nets -cap -transition -nworst 2  -max_paths 3

## Redirect the report_timing output directly to a file
redirect -file ./mapped_ee_1_chip/reports/ee_1_chip_timing_report_max.txt {report_timing -delay_type max -nets -cap -transition -nworst 2  -max_paths 8}
redirect -file ./mapped_ee_1_chip/reports/ee_1_chip_timing_report_min.txt {report_timing -delay_type min -nets -cap -transition -nworst 2  -max_paths 8}
redirect -file ./mapped_ee_1_chip/reports/ee_1_chip_power_report.txt {report_power}
redirect -file ./mapped_ee_1_chip/reports/ee_1_chip_area_report.txt {report_area}
quit
