// HDMI output using ADV7513, as on DE10-Nano
//
// Chip is getting parallel video with a data enable, and it is configured over I2C by the code
// from MiSTer project (see ../mister).

module hdmi_output (
	input  wire        clk_pix,     // 25 MHz pixel clock
	input  wire        rst_n,       // chip is configured again after reset

	// video input
	input  wire        de,          // high for visible pixels
	input  wire        hsync,
	input  wire        vsync,
	input  wire  [7:0] r,
	input  wire  [7:0] g,
	input  wire  [7:0] b,

	// ADV7513
	output wire        hdmi_tx_clk,
	output reg  [23:0] hdmi_tx_d,
	output reg         hdmi_tx_de,
	output reg         hdmi_tx_hs,
	output reg         hdmi_tx_vs,
	output wire        hdmi_i2c_scl,
	inout  wire        hdmi_i2c_sda,

	output wire        done         // chip is configured
);
	// Data is changing on falling edge of hdmi_tx_clk, chip is using the rising one
	assign hdmi_tx_clk = ~clk_pix;

	always @(posedge clk_pix) begin
		hdmi_tx_d  <= {r, g, b};
		hdmi_tx_de <= de;
		hdmi_tx_hs <= hsync;
		hdmi_tx_vs <= vsync;
	end

	hdmi_config hdmi_config_inst (
		.iCLK(clk_pix),         // made for 50 MHz, so I2C is at 10 kHz instead of 20
		.iRST_N(rst_n),
		.dvi_mode(1'b1),
		.audio_96k(1'b0),
		.limited(2'b00),
		.ypbpr(1'b0),
		.done(done),
		.I2C_SCL(hdmi_i2c_scl),
		.I2C_SDA(hdmi_i2c_sda)
	);
endmodule
