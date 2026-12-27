// Color bars on HDMI, based on colorBarDVI.v
// Copyright (C) 2022  Gwenhael Goavec-Merou <gwenhael.goavec-merou@trabucayre.com>
// SPDX-License-Identifier: MIT

module top (
	input  wire        clk_i,
	input  wire        rstn_i,
	output wire        hdmi_tx_clk,
	output reg  [23:0] hdmi_tx_d,
	output reg         hdmi_tx_de,
	output reg         hdmi_tx_hs,
	output reg         hdmi_tx_vs,
	output wire        hdmi_i2c_scl,
	inout  wire        hdmi_i2c_sda,
	output wire  [7:0] led
);
	/* 50 MHz to 25 MHz */
	wire clk_pix, lock;
	pll pll_inst (
		.clock_in(clk_i),
		.rst_in(~rstn_i),
		.clock_out(clk_pix),
		.locked(lock)
	);

	wire rst = ~lock;

	localparam HRES = 640;

	wire de_s, hsync_s, vsync_s;

	vga_core #(
		.HSZ(10), .VSZ(9)
	) vga_inst (
		.clk_i(clk_pix),
		.rst_i(rst),
		.hcount_o(),
		.vcount_o(),
		.de_o(de_s),
		.vsync_o(vsync_s),
		.hsync_o(hsync_s)
	);

	wire [7:0] r_s, g_s, b_s;
	wire       blank2_s, vsync2_s, hsync2_s;

	color_bar #(
		.H_RES(HRES/8), .PIX_SZ(8)
	) col_inst (
		.i_clk(clk_pix),
		.i_rst(rst),
		.i_blank(~de_s),
		.i_vsync(vsync_s),
		.i_hsync(hsync_s),
		.o_blank(blank2_s),
		.o_vsync(vsync2_s),
		.o_hsync(hsync2_s),
		.o_r(r_s),
		.o_g(g_s),
		.o_b(b_s)
	);

	// Data is changing on falling edge of hdmi_tx_clk, ADV7513 is using the rising one
	assign hdmi_tx_clk = ~clk_pix;

	always @(posedge clk_pix) begin
		hdmi_tx_d  <= {r_s, g_s, b_s};
		hdmi_tx_de <= ~blank2_s;
		hdmi_tx_hs <= hsync2_s;
		hdmi_tx_vs <= vsync2_s;
	end

	wire done;

	hdmi_config hdmi_config_inst (
		.iCLK(clk_pix),         // made for 50 MHz, so I2C is at 10 kHz instead of 20
		.iRST_N(lock),
		.dvi_mode(1'b1),
		.audio_96k(1'b0),
		.limited(2'b00),
		.ypbpr(1'b0),
		.done(done),
		.I2C_SCL(hdmi_i2c_scl),
		.I2C_SDA(hdmi_i2c_sda)
	);

	reg [23:0] blink = 0;
	always @(posedge clk_pix)
		blink <= blink + 1'b1;

	assign led = {blink[23], 6'b000000, done};
endmodule
