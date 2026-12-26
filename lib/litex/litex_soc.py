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
from migen.fhdl.specials import Tristate
from migen.genlib.cdc import MultiReg

from litex.gen import *

from litex.build.generic_platform import Pins, Subsignal
from litex.build.altera import AlteraPlatform

from litex.soc.cores.cpu import CPUS
from litex.soc.cores.led import LedChaser
from litex.soc.integration.soc_core import SoCCore
from litex.soc.integration.builder import Builder

from litedram.common import PhySettings
from litedram.modules import IS42S16320
from litedram.phy.dfi import Interface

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

# On DE1-SoC only, 64 MB
_sdram_io = [
    ("sdram_clock", 0, Pins(1)),
    ("sdram", 0,
        Subsignal("a",     Pins(13)),
        Subsignal("ba",    Pins(2)),
        Subsignal("cs_n",  Pins(1)),
        Subsignal("cke",   Pins(1)),
        Subsignal("ras_n", Pins(1)),
        Subsignal("cas_n", Pins(1)),
        Subsignal("we_n",  Pins(1)),
        Subsignal("dq",    Pins(16)),
        Subsignal("dm",    Pins(2)),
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

# SDRAM PHY ----------------------------------------------------------------------------------------

class SDRAMPHY(LiteXModule):
    def __init__(self, platform):
        pads = platform.request("sdram")
        cl   = 2

        self.settings = PhySettings(
            phytype       = "GENSDRPHY",
            memtype       = "SDR",
            databits      = 16,
            dfi_databits  = 16,
            nranks        = 1,
            nphases       = 1,
            rdphase       = 0,
            wrphase       = 0,
            cl            = cl,
            read_latency  = cl + 2,
            write_latency = 0,
            with_dm       = True,
        )
        self.dfi = dfi = Interface(13, 2, 1, 16)
        p0 = dfi.p0

        # Clock
        self.cd_sys_n = ClockDomain(reset_less=True)
        self.comb += [
            self.cd_sys_n.clk.eq(~ClockSignal("sys")),
            platform.request("sdram_clock").eq(~ClockSignal("sys")),
        ]

        # Commands
        self.sync += [
            pads.a.eq(p0.address),
            pads.ba.eq(p0.bank),
            pads.cs_n.eq(p0.cs_n),
            pads.cke.eq(p0.cke),
            pads.ras_n.eq(p0.ras_n),
            pads.cas_n.eq(p0.cas_n),
            pads.we_n.eq(p0.we_n),
            pads.dm.eq(p0.wrdata_mask & Replicate(p0.wrdata_en, 2)),
        ]

        # Data
        dq_o  = Signal(16)
        dq_oe = Signal()
        dq_i  = Signal(16)
        dq_n  = Signal(16)
        self.sync       += [dq_o.eq(p0.wrdata), dq_oe.eq(p0.wrdata_en), p0.rddata.eq(dq_n)]
        self.sync.sys_n += dq_n.eq(dq_i)
        for i in range(16):
            self.specials += Tristate(pads.dq[i], o=dq_o[i], oe=dq_oe, i=dq_i[i])

        # rddata is valid read_latency cycles after the command
        rddata_en = Signal(self.settings.read_latency - 1)
        self.sync += Cat(rddata_en, p0.rddata_valid).eq(Cat(p0.rddata_en, rddata_en))

# BaseSoC ------------------------------------------------------------------------------------------

class BaseSoC(SoCCore):
    def __init__(self, platform, cpu_type, cpu_variant=None, sys_clk_freq=50e6, with_sdram=False):
        self.crg = _CRG(platform)

        SoCCore.__init__(self, platform, int(sys_clk_freq),
            ident                    = f"LiteX SoC with {cpu_type} on Cyclone V",
            cpu_type                 = cpu_type,
            cpu_variant              = cpu_variant,
            integrated_rom_size      = 0x10000,
            integrated_sram_size     = 0x2000,
            uart_baudrate            = 115200,
        )

        if with_sdram:
            self.sdrphy = SDRAMPHY(platform)
            self.add_sdram("sdram",
                phy           = self.sdrphy,
                module        = IS42S16320(sys_clk_freq, "1:1"),
                l2_cache_size = 8192,
            )

        self.leds = LedChaser(
            pads         = platform.request("led"),
            sys_clk_freq = sys_clk_freq)

# Build --------------------------------------------------------------------------------------------

def main():
    parser = argparse.ArgumentParser(description="LiteX SoC on DE1-SoC and DE10-Nano.")
    parser.add_argument("--cpu-type", required=True, help="CPU to use.")
    parser.add_argument("--cpu-variant", default=None,  help="CPU variant.")
    parser.add_argument("--with-sdram", action="store_true", help="Use SDRAM, only for DE1-SoC.")
    args, _ = parser.parse_known_args()
    cpu_cls = CPUS[args.cpu_type]
    if hasattr(cpu_cls, "args_fill"):
        cpu_cls.args_fill(parser)
    args = parser.parse_args()
    if hasattr(cpu_cls, "args_read"):
        cpu_cls.args_read(args)

    name     = f"litex_{args.cpu_type}" + ("_sdram" if args.with_sdram else "")
    dest_dir = os.getcwd()
    lib_dir  = os.path.dirname(os.path.dirname(os.path.realpath(__file__)))

    # Only generate Verilog and memory content (with BIOS), Yosys and nextpnr are run from Makefile
    with tempfile.TemporaryDirectory() as output_dir:
        # LiteX looks for some of CPU sources in current directory, and downloads them when missing
        os.chdir(output_dir)
        for src in glob.glob(os.path.join(lib_dir, "femtosoc/PROCESSOR/*.v")):
            os.symlink(src, os.path.basename(src))

        platform = AlteraPlatform("5CSE", _io + (_sdram_io if args.with_sdram else []))
        soc      = BaseSoC(platform, args.cpu_type, args.cpu_variant, with_sdram=args.with_sdram)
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
