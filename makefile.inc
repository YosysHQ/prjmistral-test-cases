YOSYS_PARAM ?=
YOSYS_CMDS ?=
YOSYS_DEFS_OPT ?=
VERILOG_FILES ?= top.v
TOP ?= top
OFL ?= openFPGALoader
NEXTPNR ?= nextpnr-himbaechel
YOSYS ?= yosys
MISTRAL_CV ?= mistral-cv

ifeq ($(BOARD), de1-soc)
FPGA = 5CSEMA5F31C6
OFL_BOARD = -b de1Soc
FREQ ?= 50
else ifeq ($(BOARD), de10-nano)
FPGA = 5CSEBA6U23I7
OFL_BOARD = -b de10nano
FREQ ?= 50
else ifeq ($(BOARD), mister)
FPGA = 5CSEBA6U23I7
OFL_BOARD = -b de10nano
FREQ ?= 50
else ifeq ($(BOARD), qmtech-core)
FPGA = 5CEFA2F23C8
OFL_BOARD = -b qmtechCycloneV -c usb-blaster
FREQ ?= 50
else ifeq ($(BOARD), pocket)
FPGA = 5CEBA4F23C8
FREQ ?= 74.25
else
$(error Unknown board '$(BOARD)')
endif

ifdef BLASTER_FIRMWARE
OFL_BOARD += --probe-firmware $(BLASTER_FIRMWARE)
endif

ifdef SEED
SEED_OPT=--seed $(SEED)
endif

ifdef YOSYS_DEFS
YOSYS_DEFS_OPT=verilog_defines $(YOSYS_DEFS);
endif

SDC_OPT ?=
ifneq ($(wildcard constraints.sdc),)
SDC_OPT = --sdc constraints.sdc
endif

NEXTPNR_PARAMS ?=

all:
	@echo "Use one of targets for '$(BOARD)' board:"
	@echo " - json - running Yosys synthesis only"
	@echo " - nextpnr - Yosys + nextpnr"
	@echo " - rbf - Yosys + nextpnr + mistral-cv"
	@echo " - jtag - programming bitstream produced by nextpnr"
	@echo " - clean - remove all produced files"

json: $(TEST_CASE)_$(BOARD).json
nextpnr: $(TEST_CASE)_$(BOARD).bt
rbf: $(TEST_CASE)_$(BOARD).rbf

$(TEST_CASE)_$(BOARD).json: ../$(BOARD).vh $(VERILOG_FILES)
	@echo "Running Yosys"
	@$(YOSYS) -ql synth.log -p '$(YOSYS_DEFS_OPT) read_verilog -defer -sv $^; $(YOSYS_CMDS) synth_intel_alm $(YOSYS_PARAM) -top $(TOP); write_json $@'

$(TEST_CASE)_$(BOARD).bt: $(TEST_CASE)_$(BOARD).json $(BOARD).qsf
	@echo "Running nextpnr for '$(BOARD)' board"
	$(NEXTPNR) --device $(FPGA) --json $< -o qsf=$(BOARD).qsf -o bt=$@ --router router2 --freq $(FREQ) --timing-allow-fail $(SEED_OPT) $(SDC_OPT) $(NEXTPNR_PARAMS)

$(TEST_CASE)_$(BOARD).rbf: $(TEST_CASE)_$(BOARD).bt
	@echo "Running mistral-cv for '$(BOARD)' board"
	@$(MISTRAL_CV) comp $< $@

jtag: $(TEST_CASE)_$(BOARD).rbf
	@echo "Running openFPGALoader for '$(BOARD)' board"
	@$(OFL) $(OFL_BOARD) $<

clean:
	@rm -f synth.log $(TEST_CASE)_*.json $(TEST_CASE)_*.bt $(TEST_CASE)_*.rbf

force-nextpnr:
	$(NEXTPNR) --device $(FPGA) --json $(TEST_CASE)_$(BOARD).json -o qsf=$(BOARD).qsf -o bt=../logs/$(TEST_CASE)_$(BOARD)_$(SEED).bt --router router2 --freq $(FREQ) $(SEED_OPT) $(SDC_OPT) $(NEXTPNR_PARAMS)

.DELETE_ON_ERROR:
.PHONY: all json nextpnr force-nextpnr rbf jtag clean
