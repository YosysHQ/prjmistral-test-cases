TEST_CASE := ps2
TOP := top
YOSYS_DEFS := -DDISP_640x480_60Hz=1
VERILOG_FILES := \
	top.v \
	../lib/fpgalibs/hdl/ps2kbd.v \
	../lib/fpgalibs/hdl/vga.v \
	../lib/fpgalibs/hdl/hex_decoder_v.v \
	../lib/fpgalibs/hdl/ps2mouse.v \
	../lib/fpgalibs/hdl/mousem_v.v \
	../lib/fpgalibs/graphics/vga_core.v \
	../lib/fpgalibs/graphics/color_bar.v \
	../lib/fpgalibs/clocks/cyclonev_25MHz_clk.v

# Only clock divider runs at 50 MHz
FREQ := 25
include ../makefile.inc
