#!/bin/bash

# PDK, Netlist, SDF, and Testbench paths
PDK_VERILOG="/home/install/FOUNDRY/SCLPDK_V3.0_KIT/scl180/stdcell/fs120/4M1IL/verilog/vcs_sim_model/tsl18fs120_scl.v"
NETLIST_FILE="./chip_top_final.v"
SDF_FILE="./chip_top_final.sdf"
TB_FILE="./cpu_tb.sv"
TOP_MODULE="cpu_tb"

WORK_LIB="worklib"
CDS_LIB="./cds.lib"
HDL_VAR="./hdl.var"

set -e

# Stop if the SDF file is missing
if [ ! -f "$SDF_FILE" ]; then
    echo "ERROR: $SDF_FILE not found"
    exit 1
fi

# Setup Cadence Library Mapping
if [ ! -f "$CDS_LIB" ]; then
    echo "DEFINE $WORK_LIB ./worklib" > "$CDS_LIB"
fi

if [ ! -f "$HDL_VAR" ]; then
    echo "DEFINE LIB_MAP ( + => $WORK_LIB )" > "$HDL_VAR"
fi

mkdir -p ./worklib

# Remove the old compiled SDF so the latest one is used
rm -f ./*.sdf.X

# 1. Compile (-define SDF turns on $sdf_annotate in the testbench)
ncvlog -work $WORK_LIB -cdslib $CDS_LIB -status "$PDK_VERILOG"
ncvlog -work $WORK_LIB -cdslib $CDS_LIB -status "$NETLIST_FILE"
ncvlog -sv -define SDF -work $WORK_LIB -cdslib $CDS_LIB -status "$TB_FILE"

# 2. Elaborate with SDF delays and timing checks
ncelab -work $WORK_LIB -cdslib $CDS_LIB -timescale 1ns/1ps -access +rwc -sdf_verbose -logfile ncelab_sdf.log -status $WORK_LIB.$TOP_MODULE

# 3. Simulate
ncsim -cdslib $CDS_LIB -logfile ncsim_sdf.log -gui $WORK_LIB.$TOP_MODULE &
