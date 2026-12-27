TEST_CASE := litex_rocket
TOP := litex_rocket
YOSYS_CMDS := hierarchy -top $(TOP); setattr -unset keep_hierarchy;
VERILOG_FILES := \
	litex_rocket.v \
	$(sort $(wildcard rocket/*.v rocket/*.sv))
include ../makefile.inc
