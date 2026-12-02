read_liberty /home/lokesh/OpenSTA/test/sky130hd/sky130_fd_sc_hd__tt_025C_1v80.lib

read_verilog synthesis/sky130/csla8_b2_mapped.v
link_design csla

read_sdc reports/sky130/adder_timing.sdc

puts "===== csla8_b2 TIMING REPORT ====="

report_checks -path_delay max -format full_clock_expanded -digits 4

puts "===== csla8_b2 WORST SLACK ====="
report_worst_slack -max

puts "===== csla8_b2 AREA ====="
report_design_area
