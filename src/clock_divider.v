module clock_divider (
    input  wire clk_100m,
    input  wire rst,
    output wire clk_div
);

    wire [26:0] clk_out;

    // Vivado Binary Counter IP (27-bit width, SCLR enabled)
    c_counter_binary_0 u_counter (
        .CLK  (clk_100m),
        .SCLR (rst),
        .Q    (clk_out)
    );

    // Bit tap selector (verify port names against your local bit_selector.v)
    bit_selector u_sel (
        .clk_out (clk_out),
        .clk_div (clk_div)
    );

endmodule