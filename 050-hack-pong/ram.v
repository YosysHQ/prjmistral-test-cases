/**
 RAM
 Random access memory with 24576 x 16bit
 has two ports, both clocked @ 25MHz since M10K can use only one clock.
 First one is for the CPU that is on 1MHz, so it is using read and write strobes,
 the second port is used as read port by the vga
**/
`default_nettype none
module ram(
	input			i_clk,
	input			i_rd,		//CPU strobes
	input			i_wr,
	input  [14:0]	i_addr,		//port1
	output [15:0]	o_data,
	input  [15:0]	i_data,
	input			i_write,
	input  [14:0]	i_addr2,	//port2
	output [15:0]	o_data2
);

reg [15:0] MEM[0:24575];
//initial MEM[16'h4000]=16'hFFFF;
always @(posedge i_clk)
	if (i_wr & i_write) MEM[i_addr] <= i_data;

reg [15:0] o_data;
always @(posedge i_clk)
	if (i_rd) o_data <= MEM[i_addr];

reg[15:0] o_data2;
always @(posedge i_clk)
	o_data2 <= MEM[i_addr2];

endmodule
