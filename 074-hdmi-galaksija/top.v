//--------------------------
// Top level for Galaksija
// By: Goran Mahovlić
//--------------------------
// vendor specific library for clock
// no timescale needed

module top(
  output wire        hdmi_tx_clk,   // pixel clock
  output wire [23:0] hdmi_tx_d,     // 8-bit red, green and blue
  output wire        hdmi_tx_de,    // data enable
  output wire        hdmi_tx_hs,    // horizontal sync
  output wire        hdmi_tx_vs,    // vertical sync
  output wire        hdmi_i2c_scl,  // ADV7513 configuration
  inout  wire        hdmi_i2c_sda,
  output wire        led,           // ADV7513 is configured
`PS2_PORTS
input wire clk_i,
input wire rstn_i,

// Outputs to VGA display
output wire o_led
);

wire o_hsync, o_vsync;
wire [3:0] o_r, o_g, o_b;

`PS2_TIE_OFF

reg reset_n;
wire clk_pixel, clk_pixel_shift, clk_pixel_shift1, clk_pixel_shift2, locked;
wire S_LCD_DAT;
wire [2:0] S_vga_r; wire [2:0] S_vga_g; wire [2:0] S_vga_b;
wire S_vga_vsync; wire S_vga_hsync;
wire S_vga_vblank; wire S_vga_blank;

assign o_led = reset_n;
// visual indication of btn press
// btn(0) has inverted logic

/* 50 MHz to 25MHz */
pll pll_inst (
    .clock_in(clk_i), // 50 MHz
    .rst_in(~rstn_i),
    .clock_out(clk_pixel), // 25 MHz
    .locked(locked)
);

    // debounce reset button

  always @(posedge clk_pixel) begin
    reset_n <= rstn_i;
  end
  

  galaksija
  galaksija_inst
  (
    .clk(clk_pixel),
    .pixclk(clk_pixel),
    .reset_n(reset_n),
    .LCD_DAT(S_LCD_DAT),
    .LCD_HS(o_hsync),
    .LCD_VS(o_vsync),
    .LCD_DEN(S_vga_blank),
    .ps2Clk(ps2_clk),
    .ps2Data(ps2_data)
  );

  assign o_r = { S_LCD_DAT, S_LCD_DAT, S_LCD_DAT, S_LCD_DAT };
  assign o_g = { S_LCD_DAT, S_LCD_DAT, S_LCD_DAT, S_LCD_DAT };
  assign o_b = { S_LCD_DAT, S_LCD_DAT, S_LCD_DAT, S_LCD_DAT };
  hdmi_output hdmi_output_inst (
    .clk_pix(clk_pixel),
    .rst_n(locked),
    .de(~S_vga_blank),
    .hsync(o_hsync),
    .vsync(o_vsync),
    .r({2{o_r}}),
    .g({2{o_g}}),
    .b({2{o_b}}),
    .hdmi_tx_clk(hdmi_tx_clk),
    .hdmi_tx_d(hdmi_tx_d),
    .hdmi_tx_de(hdmi_tx_de),
    .hdmi_tx_hs(hdmi_tx_hs),
    .hdmi_tx_vs(hdmi_tx_vs),
    .hdmi_i2c_scl(hdmi_i2c_scl),
    .hdmi_i2c_sda(hdmi_i2c_sda),
    .done(led)
  );
endmodule
