`timescale 1ns/1ps
module tb;
    reg clk=0, reset=1, iv=0, ordy=0; always #5 clk=!clk;
    reg [7:0] din=0; wire ir,ov; wire [7:0] dout; wire [2:0] used;
    reg [7:0] model[0:511]; integer head=0,tail=0,i;
    reg pending=0; reg [15:0] lfsr=16'hace1;
    fifo4 dut(clk,reset,iv,ir,din,ov,ordy,dout,used);
    task step; input push_req, pop_req;
        begin
            iv=pending || push_req; ordy=pop_req; din=tail ^ 8'h5a; #1;
            if (used !== tail-head || ir !== (tail-head<4) || ov !== (tail!=head)) begin
                $display("FAIL fifo flags used=%d model=%d",used,tail-head); $finish;
            end
            if (ov && dout !== model[head]) begin $display("FAIL fifo order"); $finish; end
            pending=iv && !ir;
            if (iv && ir) begin model[tail]=din; tail=tail+1; end
            if (ov && ordy) head=head+1;
            @(negedge clk);
        end
    endtask
    initial begin
        $dumpfile("wave.vcd"); $dumpvars(0,tb);
        repeat(2) @(negedge clk); reset=0;
        repeat(6) step(1,0); step(1,1); repeat(6) step(0,1);
        for(i=0;i<160;i=i+1) begin
            lfsr={lfsr[14:0],lfsr[15]^lfsr[13]^lfsr[12]^lfsr[10]};
            step(lfsr[4],lfsr[10]);
        end
        repeat(5) step(0,1);
        $display("PASS fifo ordering, boundaries, stalls and wrap"); $finish;
    end
endmodule
