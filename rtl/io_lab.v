// The same circuit drives the Io V2 on either base board.
module io_lab #(
    parameter integer BUTTON_SAMPLES = 250000,
    parameter integer SLOT_CYCLES = 25000,
    parameter integer UART_DIV = 217
) (
    input clk, reset,
    input [23:0] io_dip,
    input [4:0] io_button,
    output [23:0] io_led,
    output [7:0] io_segment,
    output [3:0] io_select,
    output [7:0] led,
    output tx
);
    (* ASYNC_REG = "TRUE" *) reg [23:0] dip_meta, dip_sync;
    always @(posedge clk) begin
        if (reset) begin
            dip_meta <= 0;
            dip_sync <= 0;
        end else begin
            dip_meta <= io_dip;
            dip_sync <= dip_meta;
        end
    end
    assign io_led = dip_sync;

    wire [4:0] held, pressed;
    genvar i;
    generate for (i = 0; i < 5; i = i + 1) begin : keys
        button #(.SAMPLES(BUTTON_SAMPLES)) key (
            .clk(clk), .reset(reset), .raw(io_button[i]),
            .level(held[i]), .pressed(pressed[i])
        );
    end endgenerate

    wire [7:0] cpu_value;
    wire trap, bus_fault;
    soc #(.UART_DIV(UART_DIV)) processor (
        .clk(clk), .reset(reset), .leds(cpu_value), .tx(tx), .tx_ready(),
        .trap(trap), .bus_fault(bus_fault)
    );
    assign led = {trap, bus_fault, 1'b1, held};

    localparam [2:0] LIVE = 0, COUNT = 1, LAMP = 2, SNAPSHOT = 3, CPU = 4;
    reg [2:0] view;
    reg [15:0] presses, snapshot;
    always @(posedge clk) begin
        if (reset) begin
            view <= LIVE;
            presses <= 0;
            snapshot <= 0;
        end else if (pressed[0]) begin
            view <= LIVE;                          // Up
        end else if (pressed[1]) begin
            view <= COUNT;                         // Center
            presses <= presses + 1'b1;
        end else if (pressed[2]) begin
            view <= LAMP;                          // Down
        end else if (pressed[3]) begin
            view <= SNAPSHOT;                      // Left
            snapshot <= dip_sync[15:0];
        end else if (pressed[4]) begin
            view <= CPU;                           // Right
        end
    end

    reg [15:0] display_value;
    always @* begin
        case (view)
            COUNT:    display_value = presses;
            LAMP:     display_value = 16'h8888;
            SNAPSHOT: display_value = snapshot;
            CPU:      display_value = {8'b0, cpu_value};
            default:  display_value = dip_sync[15:0];
        endcase
    end
    io_display #(.SLOT_CYCLES(SLOT_CYCLES)) display (
        .clk(clk), .reset(reset), .value(display_value), .dots(view == LAMP),
        .io_select(io_select), .io_segment(io_segment)
    );
endmodule
