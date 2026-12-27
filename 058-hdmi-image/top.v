module top (
	input  wire       clk_i, 
	input  wire       rstn_i,
	output wire       hdmi_tx_clk,         // pixel clock
	output wire       [23:0] hdmi_tx_d,    // 8-bit red, green and blue
	output wire       hdmi_tx_de,          // data enable
	output wire       hdmi_tx_hs,          // horizontal sync
	output wire       hdmi_tx_vs,          // vertical sync
	output wire       hdmi_i2c_scl,        // ADV7513 configuration
	inout  wire       hdmi_i2c_sda,
	output wire       led                  // ADV7513 is configured
);

wire clk_pix, lock;

pll pll_inst (
    .clock_in(clk_i),
	.rst_in(~rstn_i),
    .clock_out(clk_pix),
    .locked(lock)
);

wire   rst_s = ~lock;

wire [9:0] x;
wire [9:0] y;
wire de_s;
wire o_hsync, o_vsync;
wire [3:0] o_r, o_g, o_b;

vga_core #(
	.HSZ(10), .VSZ(10)
) vga_inst (.clk_i(clk_pix), .rst_i(rst_s),
	.hcount_o(x), .vcount_o(y),
	.de_o(de_s),
	.vsync_o(o_vsync), .hsync_o(o_hsync)
);

wire [11:0] color;

image_rom sprite(
	.clk(clk_pix),
	.addr(y/4* 160 + x/4),
	.data_out(color));


assign o_r = ~de_s ? 4'b0000 : color[11:8];
assign o_g = ~de_s ? 4'b0000 : color[7:4];
assign o_b = ~de_s ? 4'b0000 : color[3:0];

    hdmi_output hdmi_output_inst (
        .clk_pix(clk_pix),
        .rst_n(lock),
        .de(de_s),
        .hsync(o_hsync),
        .vsync(o_vsync),
        .r({2{o_r}}),
        .g({2{o_g}}),
        .b({2{o_b}}),
        .hdmi_tx_clk,
        .hdmi_tx_d,
        .hdmi_tx_de,
        .hdmi_tx_hs,
        .hdmi_tx_vs,
        .hdmi_i2c_scl,
        .hdmi_i2c_sda,
        .done(led)
    );
endmodule
