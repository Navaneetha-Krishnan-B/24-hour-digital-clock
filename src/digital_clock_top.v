module digital_clock_top (
    input wire clk_100m
);

    wire       rst;
    wire       clk_div;
    wire [5:0] sec;
    wire [5:0] min;
    wire [4:0] hrs;
    wire       sec_tick;
    wire       min_tick;

    // VIO IP: remote active-high reset
    vio_0 u_vio (
        .clk        (clk_100m),
        .probe_out0 (rst)
    );

    // Clock divider wrapper (100 MHz -> divided clock)
    clock_divider u_clkdiv (
        .clk_100m (clk_100m),
        .rst      (rst),
        .clk_div  (clk_div)
    );

    // Seconds counter (0-59)
    seconds_counter u_sec (
        .clk  (clk_div),
        .rst  (rst),
        .sec  (sec),
        .tick (sec_tick)
    );

    // Minutes counter (0-59)
    minutes_counter u_min (
        .clk  (clk_div),
        .en   (sec_tick),
        .rst  (rst),
        .min  (min),
        .tick (min_tick)
    );

    // Hours counter (0-23)
    hours_counter u_hrs (
        .clk (clk_div),
        .en  (min_tick),
        .rst (rst),
        .hrs (hrs)
    );
ila_0 u_ila (
    .clk    (clk_div),
    .probe0 (sec),
    .probe1 (min),
    .probe2 (hrs)
);
endmodule