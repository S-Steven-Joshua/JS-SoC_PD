#!/bin/bash

# PDK, Netlist, and Testbench paths
PDK_VERILOG="/home/install/FOUNDRY/SCLPDK_V3.0_KIT/scl180/stdcell/fs120/4M1IL/verilog/vcs_sim_model/tsl18fs120_scl.v"
NETLIST_FILE="./chip_top_final.v"
TB_FILE="./cpu_tb.sv"
TOP_MODULE="cpu_tb"

WORK_LIB="worklib"
CDS_LIB="./cds.lib"
HDL_VAR="./hdl.var"

set -e

# Setup Cadence Library Mapping
if [ ! -f "$CDS_LIB" ]; then
    echo "DEFINE $WORK_LIB ./worklib" > "$CDS_LIB"
fi

if [ ! -f "$HDL_VAR" ]; then
    echo "DEFINE LIB_MAP ( + => $WORK_LIB )" > "$HDL_VAR"
fi

mkdir -p ./worklib

# 1. Compile
ncvlog -work $WORK_LIB -cdslib $CDS_LIB -status "$PDK_VERILOG"
ncvlog -work $WORK_LIB -cdslib $CDS_LIB -status "$NETLIST_FILE"
ncvlog -sv -work $WORK_LIB -cdslib $CDS_LIB -status "$TB_FILE"

# 2. Elaborate
ncelab -work $WORK_LIB -cdslib $CDS_LIB -timescale 1ns/1ps -access +rwc -notimingchecks -status $WORK_LIB.$TOP_MODULE

# 3. Simulate
ncsim -cdslib $CDS_LIB -gui $WORK_LIB.$TOP_MODULE &
