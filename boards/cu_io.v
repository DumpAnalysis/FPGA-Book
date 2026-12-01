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
    wire sysclk, locked, reset;
    SB_PLL40_CORE #(.FEEDBACK_PATH("SIMPLE"), .DIVR(4'd4),
        .DIVF(7'd39), .DIVQ(3'd5), .FILTER_RANGE(3'd2))
        pll(.REFERENCECLK(clk), .PLLOUTGLOBAL(sysclk), .LOCK(locked),
            .RESETB(1'b1), .BYPASS(1'b0));
    release_reset rr(sysclk, locked && rst_n, reset);

    io_lab panel (
        .clk(sysclk), .reset(reset), .io_dip(io_dip), .io_button(io_button),
        .io_led(io_led), .io_segment(io_segment), .io_select(io_select),
        .led(led), .tx(tx)
    );
endmodule
