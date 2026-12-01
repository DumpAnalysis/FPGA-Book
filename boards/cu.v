module top #(parameter integer MODE=0)
    (input clk, rst_n, output [7:0] led, output tx);
    wire sysclk, locked, reset;
    SB_PLL40_CORE #(.FEEDBACK_PATH("SIMPLE"), .DIVR(4'd4),
        .DIVF(7'd39), .DIVQ(3'd5), .FILTER_RANGE(3'd2))
        pll(.REFERENCECLK(clk), .PLLOUTGLOBAL(sysclk), .LOCK(locked),
            .RESETB(1'b1), .BYPASS(1'b0));
    release_reset rr(sysclk, locked && rst_n, reset);
    demo #(.FREQ(25000000),.MODE(MODE)) design_core(sysclk, reset, led, tx);
endmodule
