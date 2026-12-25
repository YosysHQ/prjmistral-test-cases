`define BOARD_FREQ 50000000

// VGA is on MiSTer analog I/O board
`define VGA_DAC_PORTS \
    output wire [5:0] vga_low,

`define VGA_DAC(clk) \
    assign vga_low = 6'h00;
