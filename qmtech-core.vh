`define BOARD_FREQ 50000000

// VGA is on daughterboard, using resistor DAC with 5 bits for red and blue, and 6 bits for green
`define VGA_DAC_PORTS \
    output wire [3:0] vga_low,

`define VGA_DAC(clk) \
    assign vga_low = 4'h0;

// There is one 32MB SDRAM chip on core board, with 9 column bits
`define SDRAM_32MB

// Digilent PS/2 PMOD is on bottom row of connector J11
`define PS2_KEYBOARD

`define PS2_PORTS \
    input wire ps2_clk, \
    input wire ps2_data,

`define PS2_TIE_OFF
