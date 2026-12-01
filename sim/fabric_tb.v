`timescale 1ns/1ps
module tb;
    reg clk=0,reset=1,valid=0,instr=0; always #5 clk=!clk;
    reg [31:0] addr=0,wd=0; reg [3:0] st=0;
    wire ready,tx,idle,bad; wire [31:0] rd,bad_addr; wire [7:0] led;
    reg [31:0] result; integer stalls;
    fabric #(.UART_DIV(4)) dut(clk,reset,valid,instr,addr,wd,st,ready,rd,led,tx,idle,bad,bad_addr);
    task transact; input [31:0] a,data; input [3:0] mask;
        begin
            addr=a; wd=data; st=mask; valid=1; stalls=0;
            @(negedge clk);
            while(!ready) begin stalls=stalls+1; @(negedge clk); end
            result=rd; @(negedge clk); valid=0;
        end
    endtask
    initial begin
        $dumpfile("wave.vcd"); $dumpvars(0,tb);
        repeat(3) @(negedge clk); reset=0;
        transact('h100,'h11223344,15); transact('h100,'h00aa0000,4); transact('h100,0,0);
        if(result!==32'h11aa3344) begin $display("FAIL fabric byte lanes"); $finish; end
        transact('h10000000,'h3c,15); transact('h10000000,0,0);
        if(result!==32'h3c) begin $display("FAIL fabric LED readback"); $finish; end
        transact('h10000004,'h4f,15); transact('h10000004,'h4b,15);
        if(stalls<20) begin $display("FAIL fabric missing UART stall"); $finish; end
        transact('h10000400,0,0); transact('h10000800,0,0);
        if(!bad || bad_addr!==32'h10000400) $display("FAIL fabric first fault");
        else $display("PASS fabric byte lanes, MMIO, backpressure and first-fault address");
        $finish;
    end
    initial begin #3000; $display("FAIL fabric timeout"); $finish; end
endmodule
