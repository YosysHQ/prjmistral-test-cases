// Project F: FPGA Graphics - Flag of Sweden (Arty Pmod VGA)
// (C)2023 Will Green, open source hardware released under the MIT License
// Learn more at https://projectf.io/posts/fpga-graphics/

`default_nettype none
`timescale 1ns / 1ps

module top_flag_sweden (
    input  wire logic clk_50m,      // 50 MHz clock
    input  wire logic btn_rst_n,    // reset button
    output wire logic hdmi_tx_clk,         // pixel clock
    output wire logic [23:0] hdmi_tx_d,    // 8-bit red, green and blue
    output wire logic hdmi_tx_de,          // data enable
    output wire logic hdmi_tx_hs,          // horizontal sync
    output wire logic hdmi_tx_vs,          // vertical sync
    output wire logic hdmi_i2c_scl,        // ADV7513 configuration
    inout  wire logic hdmi_i2c_sda,
    output wire logic led                  // ADV7513 is configured
    );

    // video signals for HDMI output
    logic vga_hsync, vga_vsync, vga_de;
    logic [3:0] vga_r, vga_g, vga_b;

    // generate pixel clock
    logic clk_pix;
    logic clk_pix_locked;
    clock_480p clock_pix_inst (
       .clk_50m,
       .rst(!btn_rst_n),  // reset button is active low
       .clk_pix,
       /* verilator lint_off PINCONNECTEMPTY */
       .clk_pix_5x(),  // not used for VGA output
       /* verilator lint_on PINCONNECTEMPTY */
       .clk_pix_locked
    );

    // display sync signals and coordinates
    localparam CORDW = 10;  // screen coordinate width in bits
    logic [CORDW-1:0] sx, sy;
    logic hsync, vsync, de;
    simple_480p display_inst (
        .clk_pix,
        .rst_pix(!clk_pix_locked),  // wait for clock lock
        .sx,
        .sy,
        .hsync,
        .vsync,
        .de
    );

    // paint colour: flag of Sweden (16:10 ratio)
    logic [3:0] paint_r, paint_g, paint_b;
    always_comb begin
        if (sy >= 400) begin  // black outside the flag area
            paint_r = 4'h0;
            paint_g = 4'h0;
            paint_b = 4'h0;
        end else if (sy > 160 && sy < 240) begin  // yellow cross horizontal
            paint_r = 4'hF;
            paint_g = 4'hC;
            paint_b = 4'h0;
        end else if (sx > 200 && sx < 280) begin  // yellow cross vertical
            paint_r = 4'hF;
            paint_g = 4'hC;
            paint_b = 4'h0;
        end else begin  // blue flag background
            paint_r = 4'h0;
            paint_g = 4'h6;
            paint_b = 4'hA;
        end
    end

    // display colour: paint colour but black in blanking interval
    logic [3:0] display_r, display_g, display_b;
    always_comb begin
        display_r = (de) ? paint_r : 4'h0;
        display_g = (de) ? paint_g : 4'h0;
        display_b = (de) ? paint_b : 4'h0;
    end

    // VGA Pmod output
    always_ff @(posedge clk_pix) begin
        vga_hsync <= hsync;
        vga_vsync <= vsync;
        vga_de <= de;
        vga_r <= display_r;
        vga_g <= display_g;
        vga_b <= display_b;
    end

    hdmi_output hdmi_output_inst (
        .clk_pix(clk_pix),
        .rst_n(clk_pix_locked),
        .de(vga_de),
        .hsync(vga_hsync),
        .vsync(vga_vsync),
        .r({2{vga_r}}),
        .g({2{vga_g}}),
        .b({2{vga_b}}),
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
