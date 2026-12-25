`default_nettype none
`timescale 1ns / 1ps

module clock_480p (
    input  wire logic clk_50m,        // input clock (BOARD_FREQ)
    input  wire logic rst,            // reset
    output      logic clk_pix,        // pixel clock
    output      logic clk_pix_5x,     // not available
    output      logic clk_pix_locked  // pixel clock locked?
    );

    pll pll_inst (
        .clock_in(clk_50m),
        .rst_in(rst),
        .clock_out(clk_pix),
        .locked(clk_pix_locked)
    );
    assign clk_pix_5x = 1'b0;
endmodule
