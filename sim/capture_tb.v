`timescale 1ns/1ps
module tb;
    reg clk=0,reset=1,sample=0,trig=0; always #5 clk=!clk;
    reg [7:0] d=0; reg [1:0] idx=0; wire [7:0] q; wire [2:0] count; wire frozen;
    integer i;
    capture4 dut(clk,reset,sample,trig,d,idx,q,count,frozen);
    initial begin
        $dumpfile("wave.vcd"); $dumpvars(0,tb);
        repeat(2) @(negedge clk); reset=0;
        for(i=1;i<=9;i=i+1) begin
            sample=1; d=i; trig=(i==6); @(negedge clk);
        end
        for(i=0;i<4;i=i+1) begin
            idx=i; #1;
            if (q !== i+3 || count!==4 || frozen!==1) begin
                $display("FAIL capture slot=%d value=%d",i,q); $finish;
            end
        end
        reset=1; @(negedge clk); reset=0; sample=0; trig=1; @(negedge clk);
        if (count!==0 || frozen!==1) $display("FAIL capture empty trigger");
        else $display("PASS capture chronology 03 04 05 06 and empty trigger");
        $finish;
    end
endmodule
