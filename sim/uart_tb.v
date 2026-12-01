`timescale 1ns/1ps
module tb;
    reg clk=0,reset=1,valid=0; always #5 clk=!clk;
    reg [7:0] d=0; wire ready,tx;
    integer j; reg [7:0] got;
    uart_tx #(.DIV(8)) dut(clk,reset,valid,d,ready,tx);
    task frame_check; input [7:0] want;
        begin
            @(negedge clk); d=want; valid=1;
            @(negedge tx); // asynchronous receiver detects start
            fork
                begin @(negedge clk); valid=0; d=~want; end
                begin
                    #40; if(tx!==0) begin $display("FAIL uart start"); $finish; end
                    for(j=0;j<8;j=j+1) begin #80; got[j]=tx; end
                    #80;
                    if(tx!==1 || got!==want) begin
                        $display("FAIL uart wanted=%h got=%h stop=%b",want,got,tx); $finish;
                    end
                end
            join
            wait(ready);
        end
    endtask
    initial begin
        $dumpfile("wave.vcd"); $dumpvars(0,tb);
        repeat(2) @(negedge clk); reset=0;
        frame_check(8'ha6); frame_check(8'h00); frame_check(8'hff);
        $display("PASS uart A6 00 FF center-sampled, 8N1"); $finish;
    end
    initial begin #6000; $display("FAIL uart timeout"); $finish; end
endmodule
