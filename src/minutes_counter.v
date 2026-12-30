`timescale 1ns / 1ps

module minutes_counter (
    input  wire       clk,
    input  wire       rst,
    input  wire       en,
    output reg  [5:0] min,
    output wire       tick
);
    always @(posedge clk or posedge rst) begin
        if (rst)
            min <= 6'd0;
        else if (en) begin
            if (min == 6'd59)
                min <= 6'd0;
            else
                min <= min + 6'd1;
        end
    end

    // Gated with 'en' so hours increments once at XX:59:59, not 60 times
    assign tick = (min == 6'd59) && en;
endmodule