module tick #(parameter integer PERIOD = 4)
             (input clk, reset, output reg pulse);
    function integer count_width(input integer n);
        integer k;
        begin
            count_width = 1;
            for (k=n-1; k>1; k=k>>1) count_width = count_width + 1;
        end
    endfunction
    localparam integer WIDTH = count_width(PERIOD);
    reg [WIDTH-1:0] count;
    always @(posedge clk) begin
        if (reset) begin
            count <= 0;
            pulse <= 0;
        end else if (count == PERIOD - 1) begin
            count <= 0;
            pulse <= 1;
        end else begin
            count <= count + 1'b1;
            pulse <= 0;
        end
    end
`ifdef FORMAL
    reg past_valid = 0;
    always @(posedge clk) begin
        past_valid <= 1;
        if (!past_valid) assume(reset);
        if (past_valid) begin
            assert(count < PERIOD);
            if ($past(reset)) begin assert(count == 0); assert(!pulse); end
            else begin
                assert(pulse == ($past(count) == PERIOD - 1));
                if (pulse) assert(count == 0);
                else assert(count == $past(count) + 1'b1);
            end
        end
        cover(past_valid && pulse);
    end
`endif
endmodule
