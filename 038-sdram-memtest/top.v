// SDRAM test, based on MemTest for MiSTer

module top (
	`VGA_DAC_PORTS
	input  wire        clk,
	input  wire  [1:0] key,       // active low
	output wire  [7:0] led,

	output wire  [3:0] o_r,
	output wire  [3:0] o_g,
	output wire  [3:0] o_b,
	output wire        o_vsync,
	output wire        o_hsync,

	output wire        sdram_clk,
	output wire        sdram_cke,
	output wire        sdram_cs_n,
	output wire        sdram_ras_n,
	output wire        sdram_cas_n,
	output wire        sdram_we_n,
	output wire  [1:0] sdram_dm,
	output wire  [1:0] sdram_ba,
	output wire [12:0] sdram_a,
	inout  wire [15:0] sdram_dq
);

// Buttons are sampled every 10ms
reg [18:0] key_cnt = 0;
reg  [1:0] key_s = 0, key_d = 0, key_r = 0;
always @(posedge clk) begin
	key_s <= ~key;
	key_d <= key_r;
	key_cnt <= key_cnt + 1'd1;
	if (key_cnt == 499999) begin
		key_cnt <= 0;
		key_r   <= key_s;
	end
end

// 0 - both chips, 1 - first, 2 - second
reg  [1:0] chip = 1;
wire       next_chip = key_r[1] & ~key_d[1];
`ifndef SDRAM_32MB // there is only one chip
always @(posedge clk) if (next_chip) chip <= (chip == 2) ? 2'd0 : chip + 1'd1;
`endif

wire restart = key_r[0] | next_chip;

wire [31:0] passcount, failcount;

tester my_memtst (
	.clk(clk),
	.rst_n(~restart),
	.chip(chip),
	.passcount(passcount),
	.failcount(failcount),
	.DRAM_CLK(sdram_clk),
	.DRAM_DQ(sdram_dq),
	.DRAM_ADDR(sdram_a),
	.DRAM_LDQM(sdram_dm[0]),
	.DRAM_UDQM(sdram_dm[1]),
	.DRAM_WE_N(sdram_we_n),
	.DRAM_CAS_N(sdram_cas_n),
	.DRAM_RAS_N(sdram_ras_n),
	.DRAM_CS_N(sdram_cs_n),
	.DRAM_BA_0(sdram_ba[0]),
	.DRAM_BA_1(sdram_ba[1])
);
assign sdram_cke = 1'b1;

wire passed = |passcount & ~|failcount;
wire failed = |failcount;

assign led = {passcount[5:0], failed, passed};

// Minutes since start, every digit is decimal
reg [25:0] sec_cnt = 0;
reg  [5:0] sec = 0;
reg [15:0] elapsed = 0;
always @(posedge clk) begin
	sec_cnt <= sec_cnt + 1'd1;
	if (sec_cnt == 49999999) begin
		sec_cnt <= 0;
		sec     <= sec + 1'd1;
		if (sec == 59) begin
			sec <= 0;
			elapsed[3:0] <= elapsed[3:0] + 1'd1;
			if (elapsed[3:0] == 9) begin
				elapsed[3:0] <= 0;
				elapsed[7:4] <= elapsed[7:4] + 1'd1;
				if (elapsed[7:4] == 9) begin
					elapsed[7:4]  <= 0;
					elapsed[11:8] <= elapsed[11:8] + 1'd1;
				end
			end
		end
	end
	if (restart) begin
		sec_cnt <= 0;
		sec     <= 0;
		elapsed <= 0;
	end
end

wire [1:0] r, g, b;
wire       ce;

vgaout showrez (
	.clk(clk),
	.rez1(passcount),
	.rez2(failcount),
	.rez3(chip),
	.bg(failed ? 6'b000100 : passed ? 6'b010000 : 6'b000001),
	.freq(16'h0050),
	.elapsed(elapsed),
	.mark(8'h00),
	.hs(o_hsync),
	.vs(o_vsync),
	.de(),
	.ce(ce),
	.b(b),
	.r(r),
	.g(g)
);
assign o_r = {r, r};
assign o_g = {g, g};
assign o_b = {b, b};

// DAC samples in middle of the pixel
`VGA_DAC(~ce)
endmodule
