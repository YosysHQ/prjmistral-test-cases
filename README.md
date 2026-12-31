# Project Mistral Test Cases

Test cases to validate NextPnR implementation for Cyclone V FPGAs.

Before running build with `make` command make sure you have mistral-cv and nextpnr-himbaechel in PATH.

When using [DE1-SoC Development and Education Kit](https://www.terasic.com.tw/cgi-bin/page/archive.pl?Language=English&CategoryNo=167&No=836) board use:

```
export BOARD=de1-soc
```

For examples using UART connect USB to serial adapter (3.3V) to GPIO 0 connector:

![DE1-SoC UART wiring](images/wiring-de1-soc.svg)

in case of using [DE10-Nano Development and Education Board](https://www.terasic.com.tw/cgi-bin/page/archive.pl?Language=English&CategoryNo=167&No=1046) board use:

```
export BOARD=de10-nano
```

For examples using UART connect USB to serial adapter (3.3V) to GPIO 0 connector:

![DE10-Nano UART wiring](images/wiring-de10-nano.svg)

in case of using DE10-Nano with [MiSTer](https://github.com/MiSTer-devel/Wiki_MiSTer/wiki) analog I/O board use:

```
export BOARD=mister
```

This is needed for all VGA examples. For examples using UART connect USB to serial adapter (3.3V) to User I/O port, by using a USB-A breakout.
This port only looks like USB, it is wired directly to FPGA pins:

![DE10-Nano User I/O port UART wiring](images/wiring-de10-nano-user-port.svg)

in case of using [QMTECH Cyclone V 5CEFA2F23 Core Board](https://github.com/ChinaQMTECH/QM_CYCLONE_V/tree/master/5CEFA2F23) use:

```
export BOARD=qmtech-core
```

For programming [openFPGALoader](https://github.com/trabucayre/openFPGALoader) is used, for using it with these boards you need to provide location to USB programmer firmware.

```
export BLASTER_FIRMWARE=~/blaster_6810.hex
```

# License

Code in Project Mistral Test Cases repository in licensed under the very permissive
[ISC Licence](https://opensource.org/licenses/ISC) or in case of third party code can be under compatible license, and that is noted in file itself. A copy of license can be found in the [`COPYING`](COPYING) file.

All new contributions must also be released under this license.
