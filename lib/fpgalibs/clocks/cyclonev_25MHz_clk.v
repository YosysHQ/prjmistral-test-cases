// Stand-in for PLL, makes 25 MHz clock out of 50 MHz input
module pll (
	input  wire clock_in,
	input  wire rst_in,
	output wire clock_out,
	output wire locked
);
	(* clkbuf_inhibit *) wire clk_in = clock_in;

	reg       clk_div = 1'b0;
	reg [4:0] cnt     = 5'd0;

	always @(posedge clk_in)
		clk_div <= ~clk_div;

	always @(posedge clock_out) begin
		if (rst_in)
			cnt <= 5'd0;
		else if (~cnt[4])
			cnt <= cnt + 1'b1;
	end

	MISTRAL_CLKBUF clk_buf(.A(clk_div), .Q(clock_out));
	assign locked    = cnt[4];
endmodule
