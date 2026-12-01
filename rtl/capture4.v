module capture4(input clk, reset, sample, trigger, input [7:0] data,
                input [1:0] index, output [7:0] value,
                output reg [2:0] count, output reg frozen);
    reg [7:0] entries [0:3];
    reg [1:0] next_slot;
    wire [1:0] oldest = (count == 4) ? next_slot : 2'd0;
    wire [1:0] slot = oldest + index;
    assign value = entries[slot];
    always @(posedge clk) begin
        if (reset) begin count <= 0; next_slot <= 0; frozen <= 0; end
        else if (!frozen) begin
            if (sample) begin
                entries[next_slot] <= data;
                next_slot <= next_slot + 1'b1;
                if (count < 4) count <= count + 1'b1;
            end
            if (trigger) frozen <= 1;
        end
    end
endmodule
