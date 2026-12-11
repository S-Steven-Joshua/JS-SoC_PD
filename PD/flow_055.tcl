set design chip_top
set util   0.55
file mkdir ./reports_055

add_tracks -honor_pitch
floorPlan -site CoreSite -r 1 $util 150.00 150.00 150.00 150.00
checkDesign -all
saveDesign ${design}_floorplan_055.enc

clearGlobalNets
globalNetConnect VDD_CORE  -type pgpin -pin VDD  -all
globalNetConnect VSS_CORE  -type pgpin -pin VSS  -all
globalNetConnect VDDO_CORE -type pgpin -pin VDDO -all
globalNetConnect VSSO_CORE -type pgpin -pin VSSO -all
globalNetConnect VDD_CORE  -type tiehi
globalNetConnect VSS_CORE  -type tielo

setAddRingMode -stacked_via_top_layer TOP_M \
    -stacked_via_bottom_layer M1 \
    -via_using_exact_crossover_size 1 \
    -orthogonal_only true \
    -skip_via_on_pin { standardcell } \
    -skip_via_on_wire_shape { noshape }
addRing -nets {VDD_CORE VSS_CORE} \
    -type core_rings \
    -follow core \
    -center 1 \
    -layer {top M3 bottom M3 left TOP_M right TOP_M} \
    -width {top 30 bottom 30 left 30 right 30} \
    -spacing {top 30 bottom 30 left 30 right 30} \
    -offset {top 10 bottom 10 left 10 right 10} \
    -snap_wire_center_to_grid None

setAddStripeMode -spacing_type edge_to_edge \
    -stacked_via_top_layer TOP_M \
    -stacked_via_bottom_layer M1 \
    -via_using_exact_crossover_size false \
    -split_vias false \
    -orthogonal_only true \
    -allow_jog { padcore_ring block_ring } \
    -skip_via_on_wire_shape { noshape }

addStripe -nets {VDD_CORE VSS_CORE} \
    -layer TOP_M -direction vertical \
    -width 11.2 -spacing 11.2 \
    -set_to_set_distance 112 \
    -start_from left -start_offset 84.28 \
    -switch_layer_over_obs true \
    -max_same_layer_jog_length 2 \
    -padcore_ring_top_layer_limit TOP_M \
    -padcore_ring_bottom_layer_limit M1 \
    -block_ring_top_layer_limit TOP_M \
    -block_ring_bottom_layer_limit M1 \
    -use_wire_group 0 \
    -snap_wire_center_to_grid None \
    -skip_via_on_pin { standardcell }

addStripe -nets {VDD_CORE VSS_CORE} \
    -layer M3 -direction horizontal \
    -width 5.6 -spacing 11.2 \
    -set_to_set_distance 224 \
    -start_from bottom -start_offset 120.4 \
    -switch_layer_over_obs true \
    -max_same_layer_jog_length 2 \
    -padcore_ring_top_layer_limit TOP_M \
    -padcore_ring_bottom_layer_limit M1 \
    -block_ring_top_layer_limit TOP_M \
    -block_ring_bottom_layer_limit M1 \
    -use_wire_group 0 \
    -snap_wire_center_to_grid None \
    -skip_via_on_pin { standardcell }

setSrouteMode -viaConnectToShape { ring stripe followpin }
sroute -connect { padPin corePin } \
    -layerChangeRange { M1(1) TOP_M(4) } \
    -padPinPortConnect { allPort oneGeom } \
    -padPinTarget { nearestTarget } \
    -corePinTarget { firstAfterRowEnd } \
    -allowJogging 1 \
    -crossoverViaLayerRange { M1(1) TOP_M(4) } \
    -nets {VDD_CORE VSS_CORE} \
    -allowLayerChange 1 \
    -targetViaLayerRange { M1(1) TOP_M(4) }
verify_drc -check_only special -limit 1000 -report ./reports_055/powerplan_drc.rpt
saveDesign ${design}_powerplan_055.enc

addEndCap -preCap feedth9 -postCap feedth9 -prefix ENDCAP
addIoFiller -cell {pfeed30000 pfeed10000 pfeed02000 pfeed01000 \
    pfeed00540 pfeed00120 pfeed00040 pfeed00010} \
    -prefix IO_FILLER
saveDesign ${design}_physcells_055.enc

setDesignMode -bottomRoutingLayer 1 -topRoutingLayer 4
setPlaceMode -reset
setPlaceMode -place_global_cong_effort high \
    -place_global_timing_effort high \
    -place_global_uniform_density true \
    -place_design_refine_place true \
    -place_global_max_density $util
setOptMode -reset
setOptMode -effort high \
    -setupTargetSlack 0.0 \
    -holdTargetSlack 0.0 \
    -fixFanoutLoad true \
    -fixDrc true \
    -fixHoldAllowSetupTnsDegrade false
place_opt_design
checkPlace ./reports_055/checkPlace.rpt
reportCongestion -hotspot
timeDesign -preCTS -outDir ./reports_055/preCTS
optDesign -preCTS -drv -outDir ./reports_055/preCTS_drv
timeDesign -preCTS -outDir ./reports_055/preCTS_final
saveDesign ${design}_placement_055.enc

delete_ccopt_clock_tree_spec
create_ccopt_clock_tree_spec
set_ccopt_property buffer_cells {bufbd1 bufbd2 bufbd4 bufbd7 \
    buffd1 buffd2 buffd4 buffd7}
set_ccopt_property inverter_cells {inv0d1 inv0d2 inv0d4 inv0d7 \
    invbd2 invbd4 invbd7}
set_ccopt_property target_skew 0.3
set_ccopt_property target_max_trans 0.5
ccopt_design
optDesign -postCTS -outDir ./reports_055/postCTS_setup
optDesign -postCTS -hold -outDir ./reports_055/postCTS_hold
timeDesign -postCTS -outDir ./reports_055/postCTS_final
timeDesign -postCTS -hold -outDir ./reports_055/postCTS_final
report_ccopt_skew_groups > ./reports_055/skew.rpt
saveDesign ${design}_cts_055.enc

setNanoRouteMode -routeInsertAntennaDiode true
setNanoRouteMode -routeAntennaCellName adiode
setNanoRouteMode -drouteFixAntenna true
setNanoRouteMode -routeWithTimingDriven true
setNanoRouteMode -routeWithSiDriven true
setNanoRouteMode -drouteSearchAndRepair true
setNanoRouteMode -drouteEndIteration 100
routeDesign -globalDetail
detailRoute

setAnalysisMode -reset
setAnalysisMode -analysisType onChipVariation -cppr both
setDelayCalMode -engine aae -SIAware true

clearDrc
verify_drc -limit 5000 -report ./reports_055/route_drc.rpt
verifyConnectivity -type regular -error 5000 -report ./reports_055/route_conn.rpt
verifyProcessAntenna -report ./reports_055/route_antenna.rpt
timeDesign -postRoute -outDir ./reports_055/postRoute
timeDesign -postRoute -hold -outDir ./reports_055/postRoute
saveDesign ${design}_route_055.enc
