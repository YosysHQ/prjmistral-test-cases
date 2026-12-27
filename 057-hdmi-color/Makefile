TEST_CASE := hdmi-color
YOSYS_DEFS := -DDISP_640x480_60Hz=1
VERILOG_FILES := \
	../lib/hdmi/hdmi_output.v \
	../lib/mister/hdmi_config.sv \
	../lib/mister/i2c.v \
	top.v ../lib/fpgalibs/graphics/vga_core.v ../lib/fpgalibs/clocks/cyclonev_25MHz_clk.v 
include ../makefile.inc
