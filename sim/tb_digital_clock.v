`timescale 1ns / 1ps

module tb_digital_clock;
    reg         clk;
    reg         rst;
    reg  [26:0] test_bus;
    wire        clk_div_out;

    wire [5:0]  sec;
    wire [5:0]  min;
    wire [4:0]  hrs;
    wire        sec_tick;
    wire        min_tick;

    integer i;
    integer errors;
    integer exp_sec, exp_min, exp_hrs;

    bit_selector u_sel (
        .clk_out (test_bus),
        .clk_div (clk_div_out)
    );

    seconds_counter u_sec (
        .clk  (clk),
        .rst  (rst),
        .sec  (sec),
        .tick (sec_tick)
    );

    minutes_counter u_min (
        .clk  (clk),
        .rst  (rst),
        .en   (sec_tick),
        .min  (min),
        .tick (min_tick)
    );

    hours_counter u_hrs (
        .clk (clk),
        .rst (rst),
        .en  (min_tick),
        .hrs (hrs)
    );

    // 100 MHz simulation clock (10 ns period)
    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("digital_clock.vcd");
        $dumpvars(0, tb_digital_clock);

        errors = 0;

        // 1. Verify bit_selector
        test_bus = 27'h3FF_FFFF; #1;
        if (clk_div_out !== 1'b0) begin
            $display("FAIL: bit_selector expected 0, got %b", clk_div_out);
            errors = errors + 1;
        end
        test_bus = 27'h400_0000; #1;
        if (clk_div_out !== 1'b1) begin
            $display("FAIL: bit_selector expected 1, got %b", clk_div_out);
            errors = errors + 1;
        end

        // 2. Apply synchronous reset
        rst = 1'b1;
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;

        if (hrs !== 5'd0 || min !== 6'd0 || sec !== 6'd0) begin
            $display("FAIL: Reset state was %02d:%02d:%02d", hrs, min, sec);
            errors = errors + 1;
        end

        // 3. Exhaustively check all 86,400 seconds of a 24-hour cycle
        for (i = 1; i <= 86400; i = i + 1) begin
            @(posedge clk);
            #1;
            exp_sec = i % 60;
            exp_min = (i / 60) % 60;
            exp_hrs = (i / 3600) % 24;

            if (sec !== exp_sec || min !== exp_min || hrs !== exp_hrs) begin
                $display("FAIL at tick %0d: got %02d:%02d:%02d, expected %02d:%02d:%02d",
                         i, hrs, min, sec, exp_hrs, exp_min, exp_sec);
                errors = errors + 1;
                if (errors >= 10) $finish;
            end

            // Print key rollover boundaries
            if (i == 59 || i == 60 || i == 3599 || i == 3600 || i == 86399 || i == 86400)
                $display("Tick %5d -> %02d:%02d:%02d", i, hrs, min, sec);
        end

        if (errors == 0)
            $display("PASS: All 86,400 ticks and bit_selector verified with 0 errors.");
        else
            $display("FAIL: %0d error(s) detected.", errors);

        $finish;
    end
endmodule