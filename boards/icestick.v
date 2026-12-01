module top #(parameter integer MODE=0)(input clk, output [4:0] led, output tx);
    reg [3:0] start = 4'b0000;
    always @(posedge clk) start <= {start[2:0],1'b1};
    wire [7:0] value;
    demo #(.FREQ(12000000),.MODE(MODE)) design_core(clk, !start[3], value, tx);
    assign led = value[4:0];
endmodule
