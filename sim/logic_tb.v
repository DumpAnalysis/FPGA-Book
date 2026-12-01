`timescale 1ns/1ps
module tb;
    reg [3:0] a,b; reg [1:0] op; wire [3:0] y; wire c;
    integer i,j,k,expected;
    logic4 dut(a,b,op,y,c);
    initial begin
        $dumpfile("wave.vcd"); $dumpvars(0,tb);
        for (k=0;k<4;k=k+1) for (i=0;i<16;i=i+1) for (j=0;j<16;j=j+1) begin
            a=i; b=j; op=k; #1;
            case(k)
                0: expected=i+j; 1: expected=i^j;
                2: expected=i&j; 3: expected=i|j;
            endcase
            if ({c,y} !== expected[4:0]) begin
                $display("FAIL logic op=%0d a=%0d b=%0d", k,i,j); $finish;
            end
        end
        $display("PASS logic 1024 input combinations"); $finish;
    end
endmodule
