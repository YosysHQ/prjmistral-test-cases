module top (
    input  wire [1:0] key,
    inout  wire       pin, // pit with pull-up on board
    output wire [7:0] led
);
    wire oe    = ~key[0];
    wire value = ~key[1];

    assign pin = oe ? value : 1'bz;

    assign led[0]   = pin;   // read back
    assign led[1]   = oe;    // pin is driven
    assign led[2]   = value; // value to drive
    assign led[7:3] = 5'b00000;
endmodule
