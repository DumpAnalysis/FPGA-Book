module top #(parameter integer MODE=0)
    (input clk, rst_n, output [7:0] led, output tx);
    wire raw_clk, fb_raw, fb, sysclk, locked, reset;
    MMCME2_BASE #(.CLKIN1_PERIOD(10.0), .CLKFBOUT_MULT_F(8.0),
        .DIVCLK_DIVIDE(1), .CLKOUT0_DIVIDE_F(32.0))
        mmcm(.CLKIN1(clk), .CLKFBIN(fb), .CLKFBOUT(fb_raw),
             .CLKOUT0(raw_clk), .LOCKED(locked), .PWRDWN(1'b0), .RST(1'b0));
    BUFG fb_buf(.I(fb_raw), .O(fb));
    BUFG sys_buf(.I(raw_clk), .O(sysclk));
    release_reset rr(sysclk, locked && rst_n, reset);
    demo #(.FREQ(25000000),.MODE(MODE)) design_core(sysclk, reset, led, tx);
endmodule
