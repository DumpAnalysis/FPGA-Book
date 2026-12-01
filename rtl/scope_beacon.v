// Freeze on event 6 and continuously transmit the four retained events in order.
module scope_beacon #(parameter integer STEP=6000000, DIV=104)
    (input clk, reset, output [7:0] leds, output tx);
    wire beat, frozen, idle;
    wire [2:0] count;
    wire [7:0] value;
    reg [7:0] event_id;
    reg [1:0] read_index;
    reg [3:0] last_sent;
    wire sample = beat && !frozen;
    wire trigger = sample && event_id == 6;
    wire send = beat && frozen && idle;
    tick #(.PERIOD(STEP)) source_tick(clk,reset,beat);
    capture4 recorder(clk,reset,sample,trigger,event_id,read_index,value,count,frozen);
    uart_tx #(.DIV(DIV)) serial(clk,reset,send,{4'h3,value[3:0]},idle,tx);
    always @(posedge clk) begin
        if (reset) begin event_id<=1; read_index<=0; last_sent<=0; end
        else begin
            if (sample) event_id<=event_id+1'b1;
            if (send) begin read_index<=read_index+1'b1; last_sent<=value[3:0]; end
        end
    end
    assign leds = {3'b000,frozen,last_sent};
endmodule
