module fifo4(input clk, reset, input in_valid, output in_ready,
             input [7:0] in_data, output out_valid, input out_ready,
             output [7:0] out_data, output reg [2:0] used);
    reg [7:0] buffer_mem [0:3];
    reg [1:0] wr, rd;
    assign in_ready = used < 4;
    assign out_valid = used != 0;
    assign out_data = buffer_mem[rd];
    wire push = in_valid && in_ready;
    wire pop = out_valid && out_ready;
    always @(posedge clk) begin
        if (reset) begin wr <= 0; rd <= 0; used <= 0; end
        else begin
            if (push) begin buffer_mem[wr] <= in_data; wr <= wr + 1'b1; end
            if (pop) rd <= rd + 1'b1;
            case ({push,pop})
                2'b10: used <= used + 1'b1;
                2'b01: used <= used - 1'b1;
                default: used <= used;
            endcase
        end
    end
endmodule
