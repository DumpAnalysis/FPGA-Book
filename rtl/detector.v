// Find overlapping 1,0,1 words in the ACCEPTED serial bit stream.
module detector(input clk, reset, valid, bit_in, output reg hit);
    localparam [1:0] EMPTY=0, ONE=1, TEN=2;
    reg [1:0] state, next_state;
    reg next_hit;
    always @* begin
        next_state=state; next_hit=0;
        if (valid) case (state)
            EMPTY: next_state=bit_in ? ONE : EMPTY;
            ONE:   next_state=bit_in ? ONE : TEN;
            TEN:   begin next_state=bit_in ? ONE : EMPTY; next_hit=bit_in; end
            default: next_state=EMPTY;
        endcase
    end
    always @(posedge clk)
        if (reset) begin state<=EMPTY; hit<=0; end
        else begin state<=next_state; hit<=next_hit; end
endmodule
