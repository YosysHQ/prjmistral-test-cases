`default_nettype none
`timescale 1ns / 1ps

module clock_sys (
    input  wire logic clk_pix,        // pixel clock
    input  wire logic rst,            // reset
    output      logic clk_sys,        // system clock
    output      logic clk_sys_locked  // system clock locked?
    );

    logic [1:0] locked = 2'b00;
    always_ff @(posedge clk_pix) locked <= rst ? 2'b00 : {locked[0], 1'b1};

    assign clk_sys = clk_pix;
    assign clk_sys_locked = locked[1];
endmodule
