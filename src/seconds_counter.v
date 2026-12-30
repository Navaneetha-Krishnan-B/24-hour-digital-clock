`timescale 1ns / 1ps

module seconds_counter (
    input  wire       clk,
    input  wire       rst,
    output reg  [5:0] sec,
    output wire       tick
);
    always @(posedge clk or posedge rst) begin
        if (rst)
            sec <= 6'd0;
        else if (sec == 6'd59)
            sec <= 6'd0;
        else
            sec <= sec + 6'd1;
    end

    assign tick = (sec == 6'd59);
endmodule