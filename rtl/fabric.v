// Native PicoRV32 bus. Each transaction generates one registered acknowledgment.
module fabric #(parameter integer UART_DIV = 217)
    (input clk, reset, valid, instr, input [31:0] addr, wdata,
     input [3:0] wstrb, output reg ready, output [31:0] rdata,
     output reg [7:0] leds, output tx, tx_ready,
     output reg bus_fault, output reg [31:0] first_bad_addr);
    localparam [31:0] LED = 32'h10000000, TX = LED + 4, STATUS = LED + 8;
    reg [31:0] ram [0:255];
    reg [31:0] ram_q;
    initial $readmemh("firmware.hex", ram);
    wire in_ram = addr[31:10] == 0;
    wire writing = |wstrb;
    wire legal_io = !instr && ((addr == LED) ||
        (addr == TX && writing && wstrb[0]) || (addr == STATUS && !writing));
    wire tx_request = !instr && addr == TX && writing && wstrb[0];
    wire accept = !reset && valid && !ready && (!tx_request || tx_ready);
    wire tx_start = accept && tx_request;
    uart_tx #(.DIV(UART_DIV)) serial(clk, reset, tx_start, wdata[7:0], tx_ready, tx);
    assign rdata = in_ram ? ram_q : addr == LED ? {24'b0, leds} :
                   addr == STATUS ? {31'b0, tx_ready} : 32'b0;
    integer lane;
    always @(posedge clk) begin
        ram_q <= ram[addr[9:2]];
        if (accept && in_ram)
            for (lane = 0; lane < 4; lane = lane + 1)
                if (wstrb[lane])
                    ram[addr[9:2]][8*lane +: 8] <= wdata[8*lane +: 8];
        if (reset) begin
            ready <= 0; leds <= 0; bus_fault <= 0; first_bad_addr <= 0;
        end else begin
            ready <= accept;
            if (accept && !instr && addr == LED && wstrb[0]) leds <= wdata[7:0];
            if (accept && !in_ram && !legal_io && !bus_fault) begin
                first_bad_addr <= addr;
                bus_fault <= 1;
            end
        end
    end
endmodule
