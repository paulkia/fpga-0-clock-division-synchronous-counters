set part "xc7a100tcsg324-1"
set top_module "top"

# Read all SystemVerilog sources and constraints
read_verilog -sv [glob *.sv]
read_xdc arty_a7_100t.xdc

# Synthesize, Place, Route, and Generate Bitstream
synth_design -top $top_module -part $part
write_verilog -force post_synth.v
opt_design
place_design
route_design

# Write timing summary and bitstream
report_timing_summary -file timing_summary.rpt
write_bitstream -force "${top_module}.bit"
report_utilization -file utilization.rpt

exit
