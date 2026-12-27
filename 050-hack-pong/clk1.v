// 1 MHz made out of 25 MHz, with strobes for memories that are running on 25 MHz
module clk1 (
	input  wire clock_in,
	output wire clock_out,
	output reg  rd,			// in the middle of the cycle, where clock_out is falling
	output reg  wr			// at the end of the cycle, just before clock_out is rising
);
	reg [4:0] cnt = 5'd0;
	reg       clk = 1'b0;

	always @(posedge clock_in) begin
		cnt <= (cnt == 5'd24) ? 5'd0 : cnt + 1'b1;
		clk <= (cnt < 5'd12);
		rd  <= (cnt == 5'd12);
		wr  <= (cnt == 5'd23);
	end

	MISTRAL_CLKBUF clk_buf(.A(clk), .Q(clock_out));
endmodule
