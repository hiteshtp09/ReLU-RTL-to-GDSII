# Design
set ::env(DESIGN_NAME) "relu"

# RTL source
set ::env(VERILOG_FILES) "$::env(DESIGN_DIR)/src/relu.v"

# Clockless combinational design
set ::env(CLOCK_PORT) ""
set ::env(RUN_CTS) 0

# Floorplanning
set ::env(FP_CORE_UTIL) 10
set ::env(PL_TARGET_DENSITY) 0.60
