// Licensed to the Apache Software Foundation (ASF) under one
// or more contributor license agreements.  See the NOTICE file
// distributed with this work for additional information
// regarding copyright ownership.  The ASF licenses this file
// to you under the Apache License, Version 2.0 (the
// "License"); you may not use this file except in compliance
// with the License.  You may obtain a copy of the License at
//
//   http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing,
// software distributed under the License is distributed on an
// "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
// KIND, either express or implied.  See the License for the
// specific language governing permissions and limitations
// under the License.
//
// Description: Apple 1 implementation for the Olimex GateMate
//
// Author.....: Lawrie Griffiths and Alan Garfield
// GateMate by Goran Mahovlić
// Date.......: 20-3-2024
//

module apple1_top #(
    parameter BASIC_FILENAME      = "roms/basic.hex",
    parameter FONT_ROM_FILENAME   = "roms/vga_font_bitreversed.hex",
    parameter RAM_FILENAME        = "roms/ram.hex",
    parameter VRAM_FILENAME       = "roms/vga_vram.bin",
    parameter WOZMON_ROM_FILENAME = "roms/wozmon.hex"
) (
  output wire        hdmi_tx_clk,   // pixel clock
  output wire [23:0] hdmi_tx_d,     // 8-bit red, green and blue
  output wire        hdmi_tx_de,    // data enable
  output wire        hdmi_tx_hs,    // horizontal sync
  output wire        hdmi_tx_vs,    // vertical sync
  output wire        hdmi_i2c_scl,  // ADV7513 configuration
  inout  wire        hdmi_i2c_sda,
  output wire        led,           // ADV7513 is configured
    `PS2_PORTS
    input  clk_i,       // 50 MHz board clock

    // I/O interface to computer
    input  i_uart_rx,         // asynchronous serial data input from computer
    output o_uart_tx,         // asynchronous serial data output to computer

    // Outputs to VGA display
    
    // Debugging ports
    output o_led,
    input rstn_i      // one btn for all
);

    wire o_hsync, o_vsync, vga_blank;
    wire [3:0] o_r, o_g, o_b;

    wire vga_bit, clk_25mhz, lock;

    `PS2_TIE_OFF

    // set the monochrome base colour here..
    assign o_r[3:0] = vga_bit ? 4'b1000 : 4'b0000;
    assign o_g[3:0] = vga_bit ? 4'b1111 : 4'b0000;
    assign o_b[3:0] = vga_bit ? 4'b1000 : 4'b0000;

/* 50 MHz to 25MHz */
pll pll_inst (
    .clock_in(clk_i), // 50 MHz
    .rst_in(~rstn_i),
    .clock_out(clk_25mhz), // 25 MHz
    .locked(lock)
);

    // debounce reset button
    wire reset_n;
    debounce reset_button (
        .clk25(clk_25mhz),
        .rst(1'b0),
        .sig_in(rstn_i),
        .sig_out(reset_n)
    );

    // debounce clear screen button
    wire clr_screen_n;
    debounce clr_button (
        .clk25(clk_25mhz),
        .rst(~reset_n),
        .sig_in(1'b1),
        .sig_out(clr_screen_n)
    );

    wire [15:0] pc_monitor;

    wire uart_cts;

    // apple one main system

    apple1 #(
        .BASIC_FILENAME (BASIC_FILENAME),
        .FONT_ROM_FILENAME (FONT_ROM_FILENAME),
        .RAM_FILENAME (RAM_FILENAME),
        .VRAM_FILENAME (VRAM_FILENAME),
        .WOZMON_ROM_FILENAME (WOZMON_ROM_FILENAME)
    ) my_apple1(
        .clk25(clk_25mhz),
        .rst_n(reset_n),

        .uart_rx(i_uart_rx),
        .uart_tx(o_uart_tx),
        .uart_cts(uart_cts),

        .ps2_clk(ps2_clk),
        .ps2_din(ps2_data),
        .ps2_select(1'b0),

        .vga_h_sync(o_hsync),
        .vga_v_sync(o_vsync),
        .vga_red(vga_bit),
        .vga_blank(vga_blank),
        .pc_monitor(pc_monitor),
        .vga_cls(~clr_screen_n),
    );

    assign o_led = pc_monitor[7];

/*
reg [31:0]count;

always @(posedge clk_25mhz) begin

if(count == 24999999) begin //Time is up
    count <= 0;             //Reset count register
    o_led <= ~o_led;            //Toggle led (in each second)
end else begin
    count <= count + 1;     //Counts 25MHz clock
    end

end
*/

  hdmi_output hdmi_output_inst (
    .clk_pix(clk_25mhz),
    .rst_n(lock),
    .de(~vga_blank),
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
