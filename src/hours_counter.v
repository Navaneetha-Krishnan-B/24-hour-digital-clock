`timescale 1ns / 1ps

module hours_counter (
    input  wire       clk,
    input  wire       rst,
    input  wire       en,
    output reg  [4:0] hrs
);
    always @(posedge clk or posedge rst) begin
        if (rst)
            hrs <= 5'd0;
        else if (en) begin
            if (hrs == 5'd23)
                hrs <= 5'd0;
            else
                hrs <= hrs + 5'd1;
        end
    end
endmodule