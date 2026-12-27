`default_nettype none
module top(
   `VGA_DAC_PORTS
   `PS2_PORTS
   input CLK,
   output LED,
   input BUT,
   output VGA_HS,
   output VGA_VS,
   output [3:0] VGA_R,
   output [3:0] VGA_G,
   output [3:0] VGA_B
);
`PS2_TIE_OFF
`VGA_DAC(clk)


wire clk;
wire locked;
pll PLL(.clock_in(CLK),.rst_in(1'b0),.clock_out(clk),.locked(locked));
wire isR;
reg [1:0] reset;
initial reset =0;
always @(posedge clk)
	if (isR|~BUT) reset <= 0;
	else if (rst) reset <= reset +1;
wire rst = ~reset[1];
assign LED = ~rst;
soc SOC(
	.i_clk25(clk),
	.i_clk(clk),	// memory has to use only one clock, so CPU is on 25 MHz too
	.i_rst(rst),
	.i_ps2_data(ps2_data),
	.i_ps2_clk(ps2_clk),
	.o_vga_hs(VGA_HS),
	.o_vga_vs(VGA_VS),
	.o_vga_r(VGA_R),
	.o_vga_g(VGA_G),
	.o_vga_b(VGA_B),
	.isR(isR),
	.i_dip1(1'b0),
	.i_dip2(1'b0),
	.i_dip3(1'b0),
	.i_dip4(1'b0)
);
   
endmodule
