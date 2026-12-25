#!/usr/bin/env python3

# LiteX SoC for DE1-SoC and DE10-Nano, based on terasic_de1soc.py from LiteX-Boards
#
# SPDX-License-Identifier: BSD-2-Clause

import os
import re
import glob
import shutil
import argparse
import tempfile

from migen import *
from migen.genlib.cdc import MultiReg

from litex.gen import *

from litex.build.generic_platform import Pins, Subsignal
from litex.build.altera import AlteraPlatform

from litex.soc.cores.cpu import CPUS
from litex.soc.cores.led import LedChaser
from litex.soc.integration.soc_core import SoCCore
from litex.soc.integration.builder import Builder

# IOs ----------------------------------------------------------------------------------------------

_io = [
    ("clk",   0, Pins(1)),
    ("rst_n", 0, Pins(1)),
    ("led",   0, Pins(8)),
    ("serial", 0,
        Subsignal("tx", Pins(1)),
        Subsignal("rx", Pins(1)),
    ),
]

# CRG ----------------------------------------------------------------------------------------------

class _CRG(LiteXModule):
    def __init__(self, platform):
        self.rst    = Signal()
        self.cd_sys = ClockDomain()

        # # #

        # Clk
        self.comb += self.cd_sys.clk.eq(platform.request("clk"))

        # Reset button (active low) or reset from SoC, also active after power on
        self.specials += MultiReg(~platform.request("rst_n") | self.rst, self.cd_sys.rst, reset=1)

# BaseSoC ------------------------------------------------------------------------------------------

class BaseSoC(SoCCore):
    def __init__(self, platform, cpu_type, cpu_variant=None, sys_clk_freq=50e6):
        self.crg = _CRG(platform)

        SoCCore.__init__(self, platform, int(sys_clk_freq),
            ident                    = f"LiteX SoC with {cpu_type} on Cyclone V",
            cpu_type                 = cpu_type,
            cpu_variant              = cpu_variant,
            integrated_rom_size      = 0x10000,
            integrated_sram_size     = 0x2000,
            uart_baudrate            = 115200,
        )

        self.leds = LedChaser(
            pads         = platform.request("led"),
            sys_clk_freq = sys_clk_freq)

# Build --------------------------------------------------------------------------------------------

def main():
    parser = argparse.ArgumentParser(description="LiteX SoC on DE1-SoC and DE10-Nano.")
    parser.add_argument("--cpu-type", required=True, help="CPU to use.")
    parser.add_argument("--cpu-variant", default=None,  help="CPU variant.")
    args, _ = parser.parse_known_args()
    cpu_cls = CPUS[args.cpu_type]
    if hasattr(cpu_cls, "args_fill"):
        cpu_cls.args_fill(parser)
    args = parser.parse_args()
    if hasattr(cpu_cls, "args_read"):
        cpu_cls.args_read(args)

    name     = f"litex_{args.cpu_type}"
    dest_dir = os.getcwd()
    lib_dir  = os.path.dirname(os.path.dirname(os.path.realpath(__file__)))

    # Only generate Verilog and memory content (with BIOS), Yosys and nextpnr are run from Makefile
    with tempfile.TemporaryDirectory() as output_dir:
        # LiteX looks for some of CPU sources in current directory, and downloads them when missing
        os.chdir(output_dir)
        for src in glob.glob(os.path.join(lib_dir, "femtosoc/PROCESSOR/*.v")):
            os.symlink(src, os.path.basename(src))

        platform = AlteraPlatform("5CSE", _io)
        soc      = BaseSoC(platform, args.cpu_type, args.cpu_variant)
        builder  = Builder(soc, output_dir=output_dir)
        builder.build(build_name=name, run=False)
        for ext in [".v", "*.init"]:
            for src in glob.glob(os.path.join(builder.gateware_dir, name + ext)):
                shutil.copy(src, dest_dir)

        # Copy CPU sources, except when already in lib
        sources = [os.path.realpath(source[0]) for source in platform.sources]
        sources = [s for s in sources if os.path.basename(s) != name + ".v" and not s.startswith(lib_dir)]
        # Include files are not always in list of sources
        for src in sources:
            with open(src) as f:
                for name_inc in re.findall(r'`include\s+"([^"]+)"', f.read()):
                    for path in platform.verilog_include_paths:
                        inc = os.path.realpath(os.path.join(path, name_inc))
                        if os.path.exists(inc) and inc not in sources:
                            sources.append(inc)
        cpu_dir = os.path.join(dest_dir, args.cpu_type) if len(sources) > 1 else dest_dir
        os.makedirs(cpu_dir, exist_ok=True)
        for src in sources:
            shutil.copy(src, cpu_dir)
        os.chdir(dest_dir)

if __name__ == "__main__":
    main()
