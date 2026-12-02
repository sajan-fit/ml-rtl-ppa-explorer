read_liberty /home/lokesh/OpenSTA/test/sky130hd/sky130_fd_sc_hd__tt_025C_1v80.lib

read_verilog synthesis/sky130/rca16_mapped.v
link_design rca

read_sdc reports/sky130/adder_timing.sdc

puts "===== RCA16 TIMING REPORT ====="
report_checks -path_delay max -format full_clock_expanded -digits 4

puts "===== RCA16 WORST SLACK ====="
report_worst_slack -max

exit
