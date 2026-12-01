module soc #(parameter integer UART_DIV = 217)
    (input clk, reset, output [7:0] leds, output tx, tx_ready, trap, bus_fault);
    wire valid, instr, ready;
    wire [31:0] addr, wdata, rdata, first_bad_addr;
    wire [3:0] wstrb;
    picorv32 #(.PROGADDR_RESET(0), .STACKADDR(1024),
        .ENABLE_COUNTERS(0), .ENABLE_REGS_DUALPORT(0),
        .TWO_CYCLE_COMPARE(1), .TWO_CYCLE_ALU(1),
        .COMPRESSED_ISA(0), .ENABLE_MUL(0), .ENABLE_DIV(0), .ENABLE_IRQ(0))
    cpu(.clk(clk), .resetn(!reset), .trap(trap),
        .mem_valid(valid), .mem_instr(instr), .mem_ready(ready),
        .mem_addr(addr), .mem_wdata(wdata), .mem_wstrb(wstrb), .mem_rdata(rdata),
        .pcpi_wr(1'b0), .pcpi_rd(32'b0), .pcpi_wait(1'b0), .pcpi_ready(1'b0), .irq(32'b0));
    fabric #(.UART_DIV(UART_DIV)) bus(clk, reset, valid, instr, addr, wdata, wstrb,
        ready, rdata, leds, tx, tx_ready, bus_fault, first_bad_addr);
endmodule
