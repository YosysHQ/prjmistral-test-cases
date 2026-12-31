[LiteX](https://github.com/enjoy-digital/litex/) SoC with FemtoRV32, running on 50 MHz with 64 MB SDRAM. Only for DE1-SoC, and DE10-Nano with MiSTer I/O board and SDRAM module.

Console is on UART (115200 baud), first button is reset.

Files are generated with:

```
../lib/litex/litex_soc.py --cpu-type=femtorv --with-sdram
```
