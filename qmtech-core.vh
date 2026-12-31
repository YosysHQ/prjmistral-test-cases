`define BOARD_FREQ 50000000

// VGA is on daughterboard, using resistor DAC with 5 bits for red and blue, and 6 bits for green
`define VGA_DAC_PORTS \
    output wire [3:0] vga_low,

`define VGA_DAC(clk) \
    assign vga_low = 4'h0;

// There is one 32MB SDRAM chip on core board, with 9 column bits
`define SDRAM_32MB

// There is no PS/2 connector, keyboard is never sending anything
`define PS2_PORTS

`define PS2_TIE_OFF \
    wire ps2_clk = 1'b1; \
    wire ps2_data = 1'b1;
