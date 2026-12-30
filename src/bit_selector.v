`timescale 1ns / 1ps

module bit_selector (
    input  wire [26:0] clk_out,
    output wire        clk_div
);
    assign clk_div = clk_out[26];
endmodule
