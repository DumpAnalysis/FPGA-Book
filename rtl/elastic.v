// One registered arithmetic stage. Its output may stall for any number of cycles.
module elastic(input clk,reset,in_valid,output in_ready,input [7:0] a,b,
               output reg out_valid,input out_ready,output reg [8:0] sum);
    assign in_ready = !out_valid || out_ready;
    always @(posedge clk) begin
        if(reset) out_valid <= 0;
        else if(in_ready) begin
            out_valid <= in_valid;
            if(in_valid) sum <= {1'b0,a} + {1'b0,b};
        end
    end
endmodule
