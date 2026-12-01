`timescale 1ns/1ps
module tb;
    reg clk=0,reset=1; always #5 clk=!clk;
    wire [7:0] leds; wire tx,idle,trap,bad;
    soc #(.UART_DIV(8)) dut(clk,reset,leds,tx,idle,trap,bad);
    integer f, frames=0, j, commits=0, cycles=0; reg [7:0] got;
    initial begin
        $dumpfile("wave.vcd"); $dumpvars(1,tb); $dumpvars(1,dut);
        f=$fopen("retire.csv","w");
        $fdisplay(f,"order,pc,insn,rd,wdata");
        repeat(5) @(negedge clk); reset=0;
    end
    always @(posedge clk) if(!reset) begin
        cycles=cycles+1;
        if(dut.cpu.rvfi_valid) begin
            $fdisplay(f,"%0d,%08h,%08h,%0d,%08h",dut.cpu.rvfi_order,
                dut.cpu.rvfi_pc_rdata,dut.cpu.rvfi_insn,dut.cpu.rvfi_rd_addr,dut.cpu.rvfi_rd_wdata);
            commits=commits+1;
        end
        if (trap || bad) begin
            $display("FAIL soc trap=%b bus_fault=%b first_bad=%h",trap,bad,dut.first_bad_addr); $finish;
        end
        if (frames==3 && idle && commits>=25) begin
            if(leds!==8'h0f) $display("FAIL soc LED wanted=0f got=%h",leds);
            else $display("PASS soc LED=0f serial=4f 4b 0a");
            $fclose(f); $finish;
        end
        if(cycles>3000) begin $display("FAIL soc timeout"); $finish; end
    end
    initial begin
        @(negedge reset);
        forever begin
            @(negedge tx); #40;
            if(tx!==0) begin $display("FAIL soc UART start"); $finish; end
            for(j=0;j<8;j=j+1) begin #80; got[j]=tx; end
            #80;
            if(tx!==1 || (frames==0 && got!==8'h4f) || (frames==1 && got!==8'h4b) ||
                (frames==2 && got!==8'h0a) || frames>2) begin
                $display("FAIL soc UART frame %0d data=%h",frames,got); $finish;
            end
            frames=frames+1;
        end
    end
endmodule
