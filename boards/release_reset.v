// A stopped clock or unlocked PLL must keep the design in reset.
module release_reset(input clk, ok, output reset);
    (* ASYNC_REG = "TRUE" *) reg [3:0] pipe = 0;
    always @(posedge clk or negedge ok)
        if (!ok) pipe <= 0;
        else pipe <= {pipe[2:0], 1'b1};
    assign reset = !pipe[3];
endmodule
