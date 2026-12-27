`define BOARD_FREQ 50000000

// Using ADV7123 video DAC with additional signals
`define VGA_DAC_PORTS \
    output wire vga_clk, \
    output wire vga_blank_n, \
    output wire vga_sync_n, \
    output wire [11:0] vga_low,

`define VGA_DAC(clk) \
    assign vga_clk = ~clk; \
    assign vga_blank_n = 1'b1; \
    assign vga_sync_n = 1'b0; \
    assign vga_low = 12'h000;

// PS/2 keyboard connector
`define PS2_PORTS \
    input wire ps2_clk, \
    input wire ps2_data,

`define PS2_TIE_OFF
