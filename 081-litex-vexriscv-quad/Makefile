TEST_CASE := litex-vexriscv-smp
TOP := litex_vexriscv_smp
YOSYS_CMDS := hierarchy -top $(TOP); setattr -unset keep_hierarchy; scratchpad -set dfflegalize.minsrst 20;
NEXTPNR_PARAMS := --parallel-refine
VERILOG_FILES := \
	litex_vexriscv_smp.v \
	$(sort $(wildcard vexriscv_smp/*.v vexriscv_smp/*.sv))
include ../makefile.inc
