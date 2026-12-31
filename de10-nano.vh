`define BOARD_FREQ 50000000

// There is no VGA connector, see mister.vh for use with MiSTer analog I/O board

// There is no PS/2 connector, keyboard is never sending anything
`define PS2_PORTS

`define PS2_TIE_OFF \
    wire ps2_clk = 1'b1; \
    wire ps2_data = 1'b1;
