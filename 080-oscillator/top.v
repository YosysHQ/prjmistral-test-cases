module top (
    input  rst,
    output  wire  [7:0] led
);

    wire osc_clk;
    wire osc_clk1;

    cyclonev_oscillator osc (
        .oscena(rst),
        .clkout(osc_clk),
        .clkout1(osc_clk1)
    );

    reg [27:0] counter = 0;
    reg [27:0] counter1 = 0;

    always @(posedge osc_clk)
        counter <= counter + 1;

    always @(posedge osc_clk1)
        counter1 <= counter1 + 1;

    assign led = { counter1[27:24], counter[27:24] };
endmodule
