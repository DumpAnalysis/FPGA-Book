module uart_tx #(parameter integer DIV = 104)
    (input clk, reset, valid, input [7:0] data, output ready, output tx);
    function integer count_width(input integer n);
        integer k;
        begin
            count_width = 1;
            for (k=n-1; k>1; k=k>>1) count_width = count_width + 1;
        end
    endfunction
    localparam integer WIDTH = count_width(DIV);
    reg [WIDTH-1:0] timer;
    reg [3:0] bits_left;
    reg [9:0] frame;
    assign ready = bits_left == 0;
    assign tx = ready ? 1'b1 : frame[0];
    always @(posedge clk) begin
        if (reset) begin timer <= 0; bits_left <= 0; frame <= 10'h3ff; end
        else if (ready) begin
            if (valid) begin
                frame <= {1'b1, data, 1'b0};
                bits_left <= 10;
                timer <= DIV - 1;
            end
        end else if (timer == 0) begin
            frame <= {1'b1, frame[9:1]};
            bits_left <= bits_left - 1'b1;
            timer <= DIV - 1;
        end else timer <= timer - 1'b1;
    end
endmodule
