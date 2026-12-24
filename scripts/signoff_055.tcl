set design chip_top
set PD     /home/icd39/23BEC1016_L29L30_ASIC/JS_SoC/pd
set KIT    /home/install/FOUNDRY/SCLPDK_V3.0_KIT/scl180
file mkdir ./reports_signoff

set fillers {}
foreach c {feedth feedth3 feedth9} {
    if {[dbGet head.libCells.name $c] != 0} { lappend fillers $c }
}
puts "### Fillers used: $fillers"
addFiller -cell $fillers -prefix FILLER -doDRC

set_verify_drc_mode -check_implant true -check_separation true -limit 5000
clearDrc
verify_drc -report ./reports_signoff/${design}.drc.rpt
puts "### Signoff DRC = [llength [dbGet top.markers -e]]"
verifyConnectivity -type all -error 5000 -report ./reports_signoff/${design}.conn.rpt
verifyConnectivity -type regular -error 5000 -report ./reports_signoff/${design}.conn_signal.rpt
verifyProcessAntenna -report ./reports_signoff/${design}.antenna.rpt -error 1000

setExtractRCMode -effortLevel low
extractRC
rcOut -spef ${design}.spef

timeDesign -postRoute       -prefix signoff_setup -outDir ./reports_signoff/timing
timeDesign -postRoute -hold -prefix signoff_hold  -outDir ./reports_signoff/timing
report_timing > ./reports_signoff/timing_report.txt
summaryReport -outdir ./reports_signoff/summaryReport

saveNetlist ${design}_postlayout.v
saveNetlist ${design}_lvs.v -includePowerGround
write_sdf ${design}_postlayout.sdf

streamOut js_soc_gds.gds \
    -mapFile $PD/gds2_fe_4l.map \
    -libName DesignLib \
    -merge [list $KIT/stdcell/fs120/4M1IL/gds/scl18fs120.gds \
                 $KIT/iopad/cio150/4M1L/gds/tsl18cio150_4lm.gds] \
    -uniquifyCellNames \
    -units 1000 \
    -mode ALL

saveDesign ${design}_signoff_055.enc
puts "### SIGNOFF DONE: js_soc_gds.gds written"
