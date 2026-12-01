// Four common-anode digits. Both output buses are active low.
// SLOT_CYCLES is at least 4; the board uses 25000 clocks per digit.
module io_display #(parameter integer SLOT_CYCLES = 25000) (
    input clk, reset,
    input [15:0] value,
    input dots,
    output reg [3:0] io_select,
    output reg [7:0] io_segment
);
    localparam integer WIDTH = $clog2(SLOT_CYCLES);
    reg [WIDTH-1:0] phase;
    reg [1:0] digit;
    reg [15:0] frame;
    reg frame_dots;
    wire [3:0] nibble = frame[4 * digit +: 4];

    // Positive logic internally. Bit 0 is a, bit 6 is g.
    function [6:0] hex_segments(input [3:0] n);
        case (n)
            4'h0: hex_segments = 7'h3f;
            4'h1: hex_segments = 7'h06;
            4'h2: hex_segments = 7'h5b;
            4'h3: hex_segments = 7'h4f;
            4'h4: hex_segments = 7'h66;
            4'h5: hex_segments = 7'h6d;
            4'h6: hex_segments = 7'h7d;
            4'h7: hex_segments = 7'h07;
            4'h8: hex_segments = 7'h7f;
            4'h9: hex_segments = 7'h6f;
            4'ha: hex_segments = 7'h77;
            4'hb: hex_segments = 7'h7c;
            4'hc: hex_segments = 7'h39;
            4'hd: hex_segments = 7'h5e;
            4'he: hex_segments = 7'h79;
            4'hf: hex_segments = 7'h71;
        endcase
    endfunction

    always @(posedge clk) begin
        if (reset) begin
            phase <= 0;
            digit <= 0;
            frame <= 0;
            frame_dots <= 0;
            io_select <= 4'hf;
            io_segment <= 8'hff;
        end else if (phase == SLOT_CYCLES - 1) begin
            io_select <= 4'hf;              // Disable the previous digit first.
            phase <= 0;
            digit <= digit + 1'b1;
            if (digit == 3) begin           // One value for the next whole frame.
                frame <= value;
                frame_dots <= dots;
            end
        end else begin
            phase <= phase + 1'b1;
            if (phase == 0)
                io_segment <= ~{frame_dots, hex_segments(nibble)};
            if (phase == 1)
                io_select <= ~(4'b0001 << digit);
        end
    end
endmodule
