// The base-board oscillator, clock generator and reset follow Chapter 19.
module top (
    input clk, rst_n,
    input [23:0] io_dip,
    input [4:0] io_button,
    output [23:0] io_led,
    output [7:0] io_segment,
    output [3:0] io_select,
    output [7:0] led,
    output tx
);
    wire raw_clk, fb_raw, fb, sysclk, locked, reset;
    MMCME2_BASE #(.CLKIN1_PERIOD(10.0), .CLKFBOUT_MULT_F(8.0),
        .DIVCLK_DIVIDE(1), .CLKOUT0_DIVIDE_F(32.0))
        mmcm(.CLKIN1(clk), .CLKFBIN(fb), .CLKFBOUT(fb_raw),
             .CLKOUT0(raw_clk), .LOCKED(locked), .PWRDWN(1'b0), .RST(1'b0));
    BUFG fb_buf(.I(fb_raw), .O(fb));
    BUFG sys_buf(.I(raw_clk), .O(sysclk));
    release_reset rr(sysclk, locked && rst_n, reset);

    io_lab panel (
        .clk(sysclk), .reset(reset), .io_dip(io_dip), .io_button(io_button),
        .io_led(io_led), .io_segment(io_segment), .io_select(io_select),
        .led(led), .tx(tx)
    );
endmodule
