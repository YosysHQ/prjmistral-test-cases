`default_nettype none
module corescore_cyclonev
(input wire i_clk,
 input wire btn0,
 output wire o_uart_tx,
 output wire q);

   // Power-up reset, also asserted while the button is pressed
   reg [1:0]  btn_sync = 2'b00;
   reg [5:0]  rst_cnt = 6'd0;
   wire       rst = !(&rst_cnt);

   always @(posedge i_clk) begin
      btn_sync <= {btn_sync[0], btn0};
      if (!btn_sync[1])
        rst_cnt <= 6'd0;
      else if (rst)
        rst_cnt <= rst_cnt + 1'b1;
   end

   assign q = o_uart_tx;

   wire [7:0]  tdata;
   wire        tlast;
   wire        tvalid;
   wire        tready;

   corescorecore corescorecore
     (.i_clk     (i_clk),
      .i_rst     (rst),
      .o_tdata   (tdata),
      .o_tlast   (tlast),
      .o_tvalid  (tvalid),
      .i_tready  (tready));

   emitter_uart #(.clk_freq_hz (`BOARD_FREQ)) emitter
     (.i_clk     (i_clk),
      .i_rst     (rst),
      .i_tdata   (tdata),
      .i_tvalid  (tvalid),
      .o_tready  (tready),
      .o_uart_tx (o_uart_tx));

endmodule
