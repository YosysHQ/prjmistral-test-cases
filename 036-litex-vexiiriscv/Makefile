TEST_CASE := litex-vexiiriscv
TOP := litex_vexiiriscv
YOSYS_CMDS := hierarchy -top $(TOP); setattr -unset keep_hierarchy;
VERILOG_FILES := \
	litex_vexiiriscv.v \
	$(sort $(wildcard vexiiriscv/*.v vexiiriscv/*.sv))
include ../makefile.inc
