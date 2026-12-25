[LiteX](https://github.com/enjoy-digital/litex/) SoC with NEORV32, running on 50 MHz without SDRAM.

Console is on UART (115200 baud), first button is reset.

Files are generated with:

```
../lib/litex/litex_soc.py --cpu-type=neorv32 --cpu-variant=lite
```

Variant is lite since fast multiplier of standard one is too slow for 50 MHz without DSP blocks.
