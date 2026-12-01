`timescale 1ns/1ps
module tb;
    reg clk=0,reset=1,valid=0,b=0; always #5 clk=!clk;
    wire hit; reg [2:0] history=0; reg expected;
    reg [15:0] randbits=16'h1d3b; integer accepted=0,hits=0,i;
    detector dut(clk,reset,valid,b,hit);
    task step; input v,d;
        begin
            valid=v; b=d; expected=0;
            if(v) begin history={history[1:0],d}; accepted=accepted+1;
                expected=accepted>=3 && history==3'b101; end
            @(negedge clk);
            if(hit!==expected) begin $display("FAIL detector history=%b",history); $finish; end
            if(hit) hits=hits+1;
        end
    endtask
    initial begin
        $dumpfile("wave.vcd"); $dumpvars(0,tb);
        repeat(2) @(negedge clk); reset=0;
        step(1,1); step(1,0); step(0,1); step(1,1); step(1,0); step(1,1);
        if(hits!=2) begin $display("FAIL detector overlap"); $finish; end
        for(i=0;i<128;i=i+1) begin
            randbits={randbits[14:0],randbits[15]^randbits[13]^randbits[12]^randbits[10]};
            step(randbits[2],randbits[8]);
        end
        $display("PASS detector overlap and valid filtering"); $finish;
    end
endmodule
