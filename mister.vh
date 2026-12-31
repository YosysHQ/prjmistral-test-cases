`define BOARD_FREQ 50000000

// VGA is on MiSTer analog I/O board
`define VGA_DAC_PORTS \
    output wire [5:0] vga_low,

`define VGA_DAC(clk) \
    assign vga_low = 6'h00;

// There is no PS/2 connector, keyboard is never sending anything
`define PS2_PORTS

`define PS2_TIE_OFF \
    wire ps2_clk = 1'b1; \
    wire ps2_data = 1'b1;
