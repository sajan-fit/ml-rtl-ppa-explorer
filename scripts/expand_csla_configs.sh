#!/bin/bash
set -euo pipefail

LIB=/home/lokesh/OpenSTA/test/sky130hd/sky130_fd_sc_hd__tt_025C_1v80.lib
MODEL=/home/lokesh/.volare/volare/sky130/versions/0fe599b2afb6708d281543108caf8310912f54af/sky130A/libs.ref/sky130_fd_sc_hd/verilog

DONT_USE="-dont_use sky130_fd_sc_hd__lpflow_inputiso0n_1 -dont_use sky130_fd_sc_hd__lpflow_inputiso0p_1 -dont_use sky130_fd_sc_hd__lpflow_inputiso1n_1 -dont_use sky130_fd_sc_hd__lpflow_inputiso1p_1 -dont_use sky130_fd_sc_hd__lpflow_inputisolatch_1 -dont_use sky130_fd_sc_hd__lpflow_isobufsrc_1 -dont_use sky130_fd_sc_hd__lpflow_isobufsrc_2 -dont_use sky130_fd_sc_hd__lpflow_isobufsrc_4 -dont_use sky130_fd_sc_hd__lpflow_isobufsrc_8 -dont_use sky130_fd_sc_hd__lpflow_isobufsrc_16 -dont_use sky130_fd_sc_hd__lpflow_isobufsrckapwr_16"

mkdir -p testbench/width8 testbench/width16 simulation/width8 simulation/width16

run_config() {
    WIDTH=$1
    BLOCK=$2
    TAG="csla${WIDTH}_b${BLOCK}"
    DIR="width${WIDTH}"

    echo "===== PROCESSING $TAG ====="

    if [ ! -f "synthesis/sky130/${TAG}_mapped.v" ]; then
        cat > "synthesis/sky130/run_${TAG}.ys" <<YOSYS
read_verilog rtl/csla/csla.v
chparam -set WIDTH $WIDTH -set BLOCK_SIZE $BLOCK csla
hierarchy -check -top csla
synth -top csla -noabc
abc -liberty $LIB $DONT_USE
stat -liberty $LIB
write_verilog -noattr synthesis/sky130/${TAG}_mapped.v
YOSYS
        yosys -s "synthesis/sky130/run_${TAG}.ys" \
            2>&1 | tee "synthesis/sky130/${TAG}_mapping.log"
    fi

    cat > "testbench/${DIR}/tb_${TAG}_mapped.v" <<TB
\`timescale 1ns/1ps
module tb_${TAG}_mapped;
reg [${WIDTH}-1:0] a,b;
reg cin;
wire [${WIDTH}-1:0] sum;
wire cout;
reg [${WIDTH}:0] expected;
integer i;
csla dut(.a(a),.b(b),.cin(cin),.sum(sum),.cout(cout));
initial begin
for(i=0;i<10000;i=i+1) begin
a=\$random;
b=\$random;
cin=\$random;
#1;
expected={1'b0,a}+{1'b0,b}+cin;
if({cout,sum} !== expected) begin
\$display("FAIL $TAG at test %0d",i);
\$fatal(1);
end
end
\$display("PASS $TAG: 10000 mapped tests");
\$finish;
end
endmodule
TB

    iverilog -g2012 -s "tb_${TAG}_mapped" \
        -o "simulation/${DIR}/${TAG}_mapped_test" \
        "$MODEL/primitives.v" "$MODEL/sky130_fd_sc_hd.v" \
        "synthesis/sky130/${TAG}_mapped.v" \
        "testbench/${DIR}/tb_${TAG}_mapped.v"

    vvp "simulation/${DIR}/${TAG}_mapped_test"

    CELLS=$(grep -o 'sky130_fd_sc_hd__[A-Za-z0-9_]*' \
        "synthesis/sky130/${TAG}_mapped.v" | wc -l)

    echo "$TAG mapped cell instances: $CELLS"
}

run_config 8 8
run_config 16 2

echo "===== ADDITIONAL CONFIGURATIONS COMPLETE ====="
