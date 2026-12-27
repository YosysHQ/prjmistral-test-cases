TEST_CASE := hdmi-mandelbrot
TOP := top_mandel
VERILOG_FILES := \
	../lib/hdmi/hdmi_output.v \
	../lib/mister/hdmi_config.sv \
	../lib/mister/i2c.v \
	top_mandel.sv \
	render_mandel.sv \
	mandelbrot.sv  \
	../lib/clock/cyclonev/clock_480p.sv \
	../lib/fpgalibs/clocks/cyclonev_25MHz_clk.v \
	../lib/clock/cyclonev/clock_sys.sv \
	../lib/display/display_480p.sv \
	../lib/display/linebuffer_simple.sv \
	../lib/display/bitmap_addr.sv \
	../lib/clock/xd.sv \
	../lib/memory/bram_sdp.sv \
	../lib/essential/debounce.sv \
	../lib/maths/mul.sv 
include ../makefile.inc
