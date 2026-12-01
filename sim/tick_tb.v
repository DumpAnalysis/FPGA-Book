`timescale 1ns/1ps
module tb;
    reg clk=0, reset=1; always #5 clk=!clk;
    wire p3,p1; integer i;
    tick #(.PERIOD(3)) dut(clk,reset,p3);
    tick #(.PERIOD(1)) every(clk,reset,p1);
    initial begin
        $dumpfile("wave.vcd"); $dumpvars(0,tb);
        repeat(2) @(negedge clk);
        reset=0;
        for(i=1;i<=12;i=i+1) begin
            @(negedge clk);
            if (p3 !== (i%3==0) || p1 !== 1'b1) begin
                $display("FAIL tick edge=%0d p3=%b p1=%b", i,p3,p1); $finish;
            end
        end
        reset=1; @(negedge clk);
        if ({p3,p1} !== 0) $display("FAIL tick reset");
        else $display("PASS tick periods 1 and 3");
        $finish;
    end
endmodule
