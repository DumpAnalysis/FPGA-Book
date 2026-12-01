module button #(parameter integer SAMPLES = 4)
    (input clk, reset, raw, output reg level, output reg pressed);
    function integer count_width(input integer n);
        integer k;
        begin
            count_width = 1;
            for (k=n-1; k>1; k=k>>1) count_width = count_width + 1;
        end
    endfunction
    localparam integer WIDTH = count_width(SAMPLES);
    (* ASYNC_REG = "TRUE" *) reg [1:0] sync_ff;
    wire synced = sync_ff[1];
    reg [WIDTH-1:0] count;
    always @(posedge clk) begin
        if (reset) begin
            sync_ff <= 0;
            count <= 0; level <= 0; pressed <= 0;
        end else begin
            sync_ff <= {sync_ff[0], raw};
            pressed <= 0;
            if (synced == level)
                count <= 0;
            else if (count == SAMPLES - 1) begin
                level <= synced; pressed <= synced; count <= 0;
            end else
                count <= count + 1'b1;
        end
    end
endmodule
