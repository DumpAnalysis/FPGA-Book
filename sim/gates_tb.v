`timescale 1ns/1ps
module tb;
    reg clk=0,reset=1; always #5 clk=!clk;
    wire r,g; integer i;
    tick #(.PERIOD(3)) spec(clk,reset,r);
    gate_tick impl(.clk(clk),.reset(reset),.pulse(g));
    initial begin
        $dumpfile("wave.vcd"); $dumpvars(1,tb);
        repeat(2) @(negedge clk);
        for(i=0;i<100;i=i+1) begin
            reset=(i==6 || i==21 || i==22 || i==58);
            @(negedge clk);
            if(g!==r || (g!==0 && g!==1)) begin
                $display("FAIL gates step=%0d rtl=%b gate=%b",i,r,g); $finish;
            end
        end
        $display("PASS gates 100 RTL and mapped samples"); $finish;
    end
endmodule
