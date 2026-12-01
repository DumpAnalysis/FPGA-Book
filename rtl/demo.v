module demo #(parameter integer FREQ = 12000000, parameter integer MODE = 0)
    (input clk, reset, output [7:0] leds, output tx);
    localparam integer DIV = (FREQ + 57600) / 115200;
    generate if (MODE == 2) begin : system_design
        wire [7:0] value;
        wire idle, trap, bus_fault;
        soc #(.UART_DIV(DIV)) system(clk, reset, value, tx, idle, trap, bus_fault);
        assign leds = {trap, bus_fault, !idle, 1'b1, value[3:0]};
    end else if (MODE == 3) begin : scope_design
        scope_beacon #(.STEP(FREQ/2),.DIV(DIV)) capture(clk, reset, leds, tx);
    end else begin : small_design
        wire beat;
        reg phase;
        tick #(.PERIOD(FREQ/2)) metronome(clk, reset, beat);
        always @(posedge clk)
            if (reset) phase <= 0;
            else if (beat) phase <= !phase;
        assign leds = {6'd0, 1'b1, phase};
        if (MODE == 1) begin : beacon
            wire idle;
            uart_tx #(.DIV(DIV)) serial(clk, reset, beat, 8'h55, idle, tx);
        end else assign tx = 1'b1;
    end endgenerate
endmodule
