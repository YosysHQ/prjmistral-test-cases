`define BOARD_FREQ 74250000

`define VGA_DAC_PORTS

`define VGA_DAC(clk)

// There is no PS/2 connector, keyboard is never sending anything
`define PS2_PORTS

`define PS2_TIE_OFF \
    wire ps2_clk = 1'b1; \
    wire ps2_data = 1'b1;
