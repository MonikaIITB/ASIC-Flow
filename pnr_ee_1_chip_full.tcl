set_global _enable_mmmc_by_default_flow      $CTE::mmmc_default

# netlist files
set design_netlisttype verilog
set init_design_uniquify 1
set init_verilog "./synthesis/ee_1_chip_netlist_mod.v"
set init_design_set_top 1
set init_top_cell "ee_1_chip"
set init_io_file "./pnr/pad.io"
setDesignMode -process 65

# library files
set init_lef_file {./lef/uk65lscllmvbbr_8m2t2f.lef
/home/vlsi54_local/UMC65_req/inline/lef/uk65lscllmvbbr.lef
/home/vlsi54_local/UMC65_req/inline/lef/u065gioll25mvir_8m1t0f1u.lef
}

# mmmc file
set init_mmmc_file {./pnr/mmmc_ee_1_chip.tcl}

# power planning
set init_pwr_net {VDD VDDIO}
set init_gnd_net {VSS VSSIO}

# initialise design
init_design

# floor planning
setDrawView fplan
setFPlanRowSpacingAndType 0 1
setIoFlowFlag 1
floorPlan -site CORE  -d {1873.7 1873.7 20.0 20.0 20.0 20.0} -noSnapToGrid -coreMarginsBy io

###Add IO Fillers.........
addIoFiller -cell {IFILLER10 IFILLER5 IFILLER1 IFILLER0} -prefix FILLER

#Set placement and routing blockage in GUI...place->specify->placement blockages-> M1, M2, M3, M4(SINCE THESE 4 ARE USED IN MACROS LEF)...DONT KNOW IF TO USE OR NOT

saveDesign ./ee_1_chip/fp1_updated.enc
addHaloToBlock -allMacro {5 5 5 5}


saveDesign ./ee_1_chip/fp1_unplaced_pin1_drc.enc

#Create Placement blockage on all Macros
createPlaceBlockage -allMacro

#Create Placement blockage around all Macros
createPlaceBlockage -type hard -allMacro -outerRingBySide {5 5 5 5}

#Create Placement blockage in between Macros, do it multiple times if needed
#createPlaceBlockage -box {108.8 108.8 640.27 296.733}
#createPlaceBlockage -box {108.8 1191.966 1764.9 1764.9}

# global net connect....
globalNetConnect VDD -type tiehi
globalNetConnect VSS -type tielo
globalNetConnect VDD -type pgpin -pin VDD  -all -verbose
globalNetConnect VSS -type pgpin -pin VSS  -all -verbose
globalNetConnect VDDIO -type pgpin -pin VDDIO  -all -verbose 
globalNetConnect VSSIO -type pgpin -pin VSSIO  -all -verbose


#rings
setAddRingMode -stacked_via_top_layer ME8 -stacked_via_bottom_layer ME1
addRing -nets {VDD VSS} -type core_rings -follow core \
-skip_via_on_wire_shape Noshape \
-layer {top ME7 bottom ME7 left ME8 right ME8} \
-width {top 5 bottom 5 left 5 right 5} -spacing {top 3 bottom 3 left 3 right 3} \
-offset {top 3 bottom 3 left 3 right 3} -center 1 -threshold 0 -jog_distance 0 \
-snap_wire_center_to_grid Grid

saveDesign ./ee_1_chip/saved_designs/fp1_unplaced_rings.enc

## Add Stripes.............
addStripe -skip_via_on_wire_shape Noshape -block_ring_top_layer_limit ME8 -max_same_layer_jog_length 0.88 -snap_wire_center_to_grid Grid -padcore_ring_bottom_layer_limit ME3 \
-set_to_set_distance 70 -skip_via_on_pin Standardcell -stacked_via_top_layer ME8 -padcore_ring_top_layer_limit ME8 -spacing 2 -merge_stripes_value 0.56 -layer ME8 \
-block_ring_bottom_layer_limit ME3 -width 2 -nets {VDD VSS} -stacked_via_bottom_layer ME1 -start_offset 20

## Add Stripes.............
#addStripe -skip_via_on_wire_shape Noshape -block_ring_top_layer_limit ME7 -max_same_layer_jog_length 0.88 -snap_wire_center_to_grid Grid -padcore_ring_bottom_layer_limit ME3 \
-set_to_set_distance 90 -skip_via_on_pin Standardcell -stacked_via_top_layer ME7 -padcore_ring_top_layer_limit ME7 -spacing 2 -merge_stripes_value 0.56 -layer ME7 \
-block_ring_bottom_layer_limit ME3 -width 2 -nets {VDD VSS} -stacked_via_bottom_layer ME1 -start_offset 15 -direction horizontal

# special route
sroute -connect { corePin blockPin padPin floatingStripe } \
-layerChangeRange { ME1 ME8 }  \
-blockPinTarget { nearestTarget } -corePinTarget { firstAfterRowEnd }\
-allowJogging 1 -crossoverViaLayerRange { ME1 ME8 } \
-nets { VDD VSS} -allowLayerChange 1 \
-targetViaLayerRange { ME1 ME8 }\
-padPinTarget {nearestTarget} -floatingStripeTarget {blockring ring stripe ringpin blockpin followpin} \
-padPinPortConnect {allPort oneGeom}  -blockPin useLef


setEndCapMode -leftEdge WT3R -rightEdge WT3R;
addEndCap -coreBoundaryOnly 

addWellTap -cell WT3R -cellInterval 15 -fixedGap -prefix ee_1_chip

# place standard cells
#setPlaceMode -timingDriven true -congEffort auto -ignoreScan true -placeIoPins true
refine_macro_place
#place_opt_design -out_dir ./ee_1_chip/saved_designs/place_opt_Timing
place_design
checkPlace
setDrawView place

setDelayCalMode -SIAware true
saveDesign ./ee_1_chip/saved_designs/physical_design1/fp1_placed.enc

# addtiepins
setTieHiLoMode -cell "TIE1R TIE0R" -maxFanout 15 
addTieHiLo

### Setting for preCTS......
setOptMode -fixCap true -fixTran true -fixFanoutLoad false -simplifyNetlist false 
setDelayCalMode -SIAware true
timeDesign -preCTS -idealClock -numPaths 50 -prefix preCTS -outDir /./ee_1_chip/saved_Designs/physical_design1/preCTSTiming
report_timing
optDesign -preCTS -drv -outDir ./cadence/ee_1_chip/saved_Designs/physical_design1/preCTSOptTiming

### Clock Tree Synthesis.........
create_ccopt_clock_tree_spec
ccopt_design -outDir ./ee_1_chip/saved_Designs/physical_design1/ccOptTiming

### Post CTS Optimization.....
timeDesign -postCTS -outDir ./ee_1_chip/saved_Designs/physical_design1/postCTSTiming
report_timing
optDesign -postCTS -drv -outDir ./ee_1_chip/saved_Designs/physical_design1/postCTSOptTiming/

saveDesign ./ee_1_chip/saved_designs/physical_design1/fp1_CTS.enc

#-markFixed
#Fillers being added in a FIXED mode to the whole design. Some subsequent operations, such as antenna fixing, may fail due to #fillers being marked as 'FIXED'
#addFiller command is running on a postRoute database. It is recommended to be followed by ecoRoute -target command to make the DRC clear

#Routing
setEndCapMode -reset
setEndCapMode -boundary_tap false
setNanoRouteMode  -timingEngine {}
setNanoRouteMode -routeWithTimingDriven true
setNanoRouteMode -routeWithSiDriven true
setNanoRouteMode  -routeWithSiPostRouteFix true
setNanoRouteMode  -routeTdrEffort 5
setNanoRouteMode  -routeTopRoutingLayer default
setNanoRouteMode  -routeBottomRoutingLayer default
setNanoRouteMode  -drouteEndIteration 15
setNanoRouteMode -drouteFixAntenna true
setNanoRouteMode -routeInsertAntennaDiode    true
setNanoRouteMode -routeAntennaCellName {}
setNanoRouteMode -drouteSearchAndRepair true
setNanoRouteMode -drouteStartIteration 0
setNanoRouteMode -routeUseAutoVia true
setNanoRouteMode -drouteAutoStop false
routeDesign -globalDetail -wireOpt

saveDesign ./ee_1_chip/saved_Designs/physical_design1/fp1_routed.enc

### Post Route Analysis.......0.0
setAnalysisMode -analysisType onChipVariation
setDelayCalMode -SIAware true
setOptMode -fixCap true -fixTran true -fixFanoutLoad false
#In above command Maximum fanout design rule violations are not repaired by default. Incase of Fanout Voilation, specify setOptMode -fixFanoutLoad true

## optional when there is any violation....
optDesign -postRoute -outDir ./ee_1_chip/saved_Designs/physical_design1/postRouteOptTiming1
optDesign -postRoute -hold
optDesign -postRoute -hold

setAnalysisMode -analysisType onChipVariation -checkType hold
timeDesign -postRoute -outDir ./ee_1_chip/saved_Designs/physical_design1/postRouteTiming_ocv
report_timing
timeDesign -postRoute -hold -outDir ./ee_1_chip/saved_Designs/physical_design1/postRouteTiming_Hold
setAnalysisMode -analysisType onChipVariation -checkType setup
timeDesign -postRoute -outDir ./ee_1_chip/saved_Designs/physical_design1/postRouteTiming_setup_ocv

##when there is still any violation....
#setOptMode -fixCap true -fixTran true -fixFanoutLoad true -fixHoldAllowOverlap true -postRouteHoldRecovery auto -holdTargetSlack 0.5 -fixHoldAllowResizing true -setupTargetSlack 0.5 -fixHoldAllowSetupTnsDegrade false
#optDesign -postRoute -hold

#optDesign -postRoute -setup -hold -outDir ./ee_1_chip/saved_Designs/physical_design1/postRouteOptTiming_ocv

saveDesign ./ee_1_chip/saved_Designs/physical_design1/fp1_timing.enc

setExtractRCMode -engine postRoute -effortLevel low
setAnalysisMode -checkType hold -analysisType onChipVariation
report_timing
extractRC

# add filler cells
set fillerCells [list  FIL1R FIL2R FIL4R FIL8R FIL16R FIL32R FIL64R  ]
setFillerMode -corePrefix ee_1_chip_FILL -core $fillerCells
addFiller -cell $fillerCells -prefix ee_1_chip_FILL
 


report_timing
report_power -outfile ./ee_1_chip/saved_Designs/physical_design1/power.rpt
report_constraint -all_violators
report_ccopt_skew_groups
report_area
###Verify Geometry
verifyGeometry -allowSameCellViols -noSameNet -noOverlap -report ./ee_1_chip/saved_designs/physical_design1/Geom_ocv.rpt
setVerifyGeometryMode -area { 0 0 0 0 } -minWidth true -minSpacing true -minArea true -sameNet true -short true -overlap true -offRGrid false -offMGrid true -mergedMGridCheck true -minHole true -implantCheck true -minimumCut true -minStep true -viaEnclosure true -antenna false -insuffMetalOverlap true -pinInBlkg false -diffCellViol true -sameCellViol false -padFillerCellsOverlap true -routingBlkgPinOverlap true -routingCellBlkgOverlap true -regRoutingOnly false -stackedViasOnRegNet false -wireExt true -useNonDefaultSpacing false -maxWidth true -maxNonPrefLength -1 -error 1000
verifyGeometry
setVerifyGeometryMode -area { 0 0 0 0 }


###Verify DRC
get_verify_drc_mode -disable_rules -quiet
get_verify_drc_mode -quiet -area
get_verify_drc_mode -quiet -layer_range
get_verify_drc_mode -check_implant -quiet
get_verify_drc_mode -check_implant_across_rows -quiet
get_verify_drc_mode -check_ndr_spacing -quiet
get_verify_drc_mode -check_only -quiet
get_verify_drc_mode -check_same_via_cell -quiet
get_verify_drc_mode -exclude_pg_net -quiet
get_verify_drc_mode -ignore_trial_route -quiet
get_verify_drc_mode -max_wrong_way_halo -quiet
get_verify_drc_mode -use_min_spacing_on_block_obs -quiet
get_verify_drc_mode -limit -quiet
set_verify_drc_mode -disable_rules {} -check_implant true -check_implant_across_rows false \
-check_ndr_spacing false -check_same_via_cell false -exclude_pg_net false -ignore_trial_route false \
-report ./ee_1_chip/saved_Designs/physical_design1/drc.rpt -limit 1000
verify_drc
set_verify_drc_mode -area {0 0 0 0}

#ecoRoute -modifyOnlyLayers 1:2

#setNanoRouteMode -quiet -routeWithEco true
#ecoRoute -modifyOnlyLayers 1:2
#setNanoRouteMode -quiet -routeSelectedNetOnly false
#globalDetailRoute 180.0 700.0 900.0 1190.0

##Verify Connectivity
verifyConnectivity -type regular -error 500 -warning 500 -report ./ee_1_chip/saved_Designs/physical_design1/Conn_regular.rpt
verifyConnectivity -type special -error 500 -warning 500 -report ./ee_1_chip/saved_Designs/physical_design1/Conn_special.rpt

saveDesign ./ee_1_chip/saved_Designs/physical_design1/fp2_last.enc

# Export the DesignExchangeFormat, v, spef, sdf, lef, and lib files
global dbgLefDefOutVersion
set dbgLefDefOutVersion 5.8
defOut -floorplan -netlist -routing "/./ee_1_chip/saved_Designs/physical_design1/ee_1_chip.def"
saveDesign "./ee_1_chip/saved_Designs/physical_design1/ee_1_chip_done.enc" –def

saveNetlist "./ee_1_chip/saved_Designs/physical_design1/ee_1_chip1.v" -phys -includePowerGround -exportTopPGNets -excludeLeafCell -excludeCellInst {FIL1R FIL2R FIL4R FIL8R FIL16R FIL32R FIL64R WT3R IFILLER10 IFILLER5 IFILLER1 IFILLER0 ICORNER}


##################################ALSO CHECK IF TIE CELLS NEEDED TO BE EXCLUDED################################################
puts "--------Save models for hierarchical flow------"
saveModel -sdf -spef -dir ./ee_1_chip/saved_Designs/physical_design1/ee_1_chip_hier_data
extractRC -outfile "./ee_1_chip/saved_Designs/physical_design1/ee_1_chip.cap"
rcOut -spef "./ee_1_chip/saved_Designs/physical_design1/ee_1_chip.spef"
write_sdf "./ee_1_chip/saved_Designs/physical_design1/ee_1_chip.sdf"

##CORRECT GDS OF IO PADS??

# Generate GDSII file from Innovus database
setStreamOutMode -snapToMGrid true
streamOut "./ee_1_chip/saved_Designs/physical_design1/ee_1_chip.gdsII" -structureName ee_1_chip -mode ALL \
-outputMacros -stripes 1 -mapFile ./umc65_streamOut.map \
-merge [list /home/vlsi54_local/UMC65_req/inline/gds/uk65lscllmvbbr.gds /home/vlsi54_local/UMC65_req/inline/gds/u065gioll25mvir_8m1t0f1u.gds ]

