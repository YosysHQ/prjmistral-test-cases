module top (
    input  clk,
    output  wire  [7:0] led
);

    reg [24:0] counter = 0;
    reg [7:0] clk_in = 0;
    wire [7:0] clk_out;

    wire [7:0] active = 8'd1 << counter[24:22];

    always @(posedge clk) begin
        counter <= counter + 1;
        clk_in <= (counter[21:20] == 2'b01) ? active : 8'd0;
    end

    MISTRAL_CLKBUF clkbuf_0 (.A(clk_in[0]), .Q(clk_out[0]));
    MISTRAL_CLKBUF clkbuf_1 (.A(clk_in[1]), .Q(clk_out[1]));
    MISTRAL_CLKBUF clkbuf_2 (.A(clk_in[2]), .Q(clk_out[2]));
    MISTRAL_CLKBUF clkbuf_3 (.A(clk_in[3]), .Q(clk_out[3]));
    MISTRAL_CLKBUF clkbuf_4 (.A(clk_in[4]), .Q(clk_out[4]));
    MISTRAL_CLKBUF clkbuf_5 (.A(clk_in[5]), .Q(clk_out[5]));
    MISTRAL_CLKBUF clkbuf_6 (.A(clk_in[6]), .Q(clk_out[6]));
    MISTRAL_CLKBUF clkbuf_7 (.A(clk_in[7]), .Q(clk_out[7]));

    reg [7:0] state = 0;

    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin : check
            always @(posedge clk_out[i])
                if (active[i])
                    state[i] <= ~state[i];
        end
    endgenerate

    assign led = state;
endmodule
