TEST_CASE := litex-kianv
TOP := litex_kianv
VERILOG_FILES := \
	litex_kianv.v \
	$(sort $(wildcard kianv/*.v kianv/*.sv))
YOSYS_DEFS := -DFPGA_MULTIPLIER
include ../makefile.inc
