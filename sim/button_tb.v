`timescale 1ns/1ps
module tb;
    reg clk=0, reset=1, raw=0; always #5 clk=!clk;
    wire level,pressed; integer rises=0;
    button #(.SAMPLES(3)) dut(clk,reset,raw,level,pressed);
    always @(posedge clk) if (!reset && pressed) rises=rises+1;
    task hold; input value; input integer n;
        begin raw=value; repeat(n) @(negedge clk); end
    endtask
    initial begin
        $dumpfile("wave.vcd"); $dumpvars(0,tb);
        repeat(2) @(negedge clk); reset=0;
        hold(1,1); hold(0,1); hold(1,2); hold(0,5);
        if (level !== 0 || rises != 0) begin $display("FAIL button bounce"); $finish; end
        hold(1,4);
        if (level !== 0) begin $display("FAIL button early"); $finish; end
        hold(1,4);
        if (level !== 1 || rises!=1) begin $display("FAIL button edge"); $finish; end
        hold(0,6);
        if (level !== 0 || rises!=1) $display("FAIL button release");
        else $display("PASS button rejects bounce and counts one press");
        $finish;
    end
endmodule
