# Common timing constraints for 8-bit combinational adders

create_clock -name VCLK -period 10.0

set_input_delay 0.0 -clock VCLK [all_inputs]
set_output_delay 0.0 -clock VCLK [all_outputs]

set_input_transition 0.1 [all_inputs]
set_load 0.01 [all_outputs]
