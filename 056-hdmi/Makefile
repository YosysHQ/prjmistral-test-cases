TEST_CASE := hdmi
YOSYS_DEFS := -DDISP_640x480_60Hz=1
VERILOG_FILES := \
	top.v \
	../lib/mister/hdmi_config.sv \
	../lib/mister/i2c.v \
	../lib/fpgalibs/graphics/color_bar_shade.v \
	../lib/fpgalibs/graphics/vga_core.v \
	../lib/fpgalibs/clocks/cyclonev_25MHz_clk.v

# Only clock divider runs at 50 MHz
FREQ := 25
include ../makefile.inc
