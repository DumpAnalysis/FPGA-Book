`timescale 1ns/1ps
module tb;
    reg clk=0, reset=1; always #5 clk=!clk;
    wire [7:0] led; wire tx;
    scope_beacon #(.STEP(5),.DIV(4)) dut(clk,reset,led,tx);
    integer i,j; reg [7:0] got;
    initial begin
        $dumpfile("wave.vcd"); $dumpvars(0,tb);
        repeat(3) @(negedge clk); reset=0;
        for(i=0;i<6;i=i+1) begin
            @(negedge tx); #20;
            for(j=0;j<8;j=j+1) begin #40; got[j]=tx; end
            #40;
            if (tx!==1 || got!==(8'h33+i%4) || !led[4]) begin
                $display("FAIL scope frame %d got %h LED %h",i,got,led); $finish;
            end
        end
        $display("PASS scope serial=345634 capture frozen"); $finish;
    end
    initial begin #6000; $display("FAIL scope timeout"); $finish; end
endmodule
