`timescale 1ns/1ps
module tb;
    reg clk=0,reset=1,iv=0,ordy=0; always #5 clk=!clk;
    reg [7:0] a,b; wire ir,ov; wire [8:0] sum;
    reg pending=0; reg [8:0] expected[0:255]; integer w=0,r=0,i; reg [15:0] seq=16'hbd13;
    elastic dut(clk,reset,iv,ir,a,b,ov,ordy,sum);
    task step; input offer,consume;
        begin
            iv=pending || offer; ordy=consume; a=w*17+250; b=w*31+84; #1;
            if(ov!==(w!=r)) begin $display("FAIL elastic valid"); $finish; end
            if(ov && sum!==expected[r]) begin $display("FAIL elastic data"); $finish; end
            if(ov && ordy) r=r+1;
            pending=iv && !ir;
            if(iv && ir) begin expected[w]={1'b0,a}+{1'b0,b}; w=w+1; end
            @(negedge clk);
        end
    endtask
    initial begin
        $dumpfile("wave.vcd"); $dumpvars(0,tb);
        repeat(2) @(negedge clk); reset=0;
        step(1,0); repeat(5) step(1,0); repeat(12) step(1,1);
        for(i=0;i<120;i=i+1) begin
            seq={seq[14:0],seq[15]^seq[13]^seq[12]^seq[10]};
            step(seq[1],seq[5]);
        end
        step(0,1); step(0,1);
        if(w!=r) $display("FAIL elastic drain");
        else $display("PASS elastic held sums, replaced and drained");
        $finish;
    end
endmodule
