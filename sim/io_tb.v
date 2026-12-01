`timescale 1ns/1ps
module tb;
    localparam integer SLOT = 8, BAUD_DIV = 8;
    reg clk = 0, reset = 1;
    always #20 clk = !clk;                   // 25 MHz
    reg [23:0] dip = 0;
    reg [4:0] buttons = 0;
    wire [23:0] leds;
    wire [7:0] segments, base_led;
    wire [3:0] select_n;
    wire tx;
    io_lab #(.BUTTON_SAMPLES(4), .SLOT_CYCLES(SLOT), .UART_DIV(BAUD_DIV)) dut (
        .clk(clk), .reset(reset), .io_dip(dip), .io_button(buttons),
        .io_led(leds), .io_segment(segments), .io_select(select_n), .led(base_led), .tx(tx)
    );

    task fail(input string reason);
        begin $display("FAIL io %s", reason); $finish; end
    endtask
    task cycles(input integer n);
        repeat (n) @(negedge clk);
    endtask
    task tap(input integer index);
        begin
            buttons[index] = 1; cycles(10);
            if (base_led[4:0] !== (5'b00001 << index)) fail("button to base LED map");
            buttons[index] = 0; cycles(10);
            if (base_led[4:0] !== 0) fail("button release");
        end
    endtask
    // Decode the actual cathode pins; bit 7 (the point) is checked separately.
    function [3:0] decode(input [6:0] low_segments);
        case (low_segments)
            7'h40: decode=0;     7'h79: decode=1;     7'h24: decode=2;     7'h30: decode=3;
            7'h19: decode=4;     7'h12: decode=5;     7'h02: decode=6;     7'h78: decode=7;
            7'h00: decode=8;     7'h10: decode=9;     7'h08: decode=4'ha;  7'h03: decode=4'hb;
            7'h46: decode=4'hc;  7'h21: decode=4'hd;  7'h06: decode=4'he;  7'h0e: decode=4'hf;
            default: decode=4'bxxxx;
        endcase
    endfunction
    task read_panel(output reg [15:0] word, input bit dots);
        integer i, pos;
        reg [3:0] seen;
        begin
            cycles(8*SLOT);                    // Allow a complete frame boundary.
            word = 0; seen = 0;
            for (i=0; i<4*SLOT; i=i+1) begin
                case (select_n)
                    4'he: pos=0; 4'hd: pos=1; 4'hb: pos=2; 4'h7: pos=3;
                    default: pos=-1;
                endcase
                if (pos >= 0) begin
                    if (segments[7] !== !dots) fail("decimal point polarity");
                    seen[pos] = 1;
                    word[4*pos +: 4] = decode(segments[6:0]);
                end
                cycles(1);
            end
            if (seen !== 4'hf) fail("missing digit");
        end
    endtask
    task expect_word(input [15:0] expected, input bit dots);
        reg [15:0] observed;
        begin
            read_panel(observed,dots);
            if (observed !== expected) begin
                $display("FAIL io display wanted=%04h got=%04h",expected,observed); $finish;
            end
        end
    endtask

    reg [3:0] previous_select = 4'hf;
    reg [7:0] previous_segments = 8'hff;
    always @(posedge clk) begin
        #1;
        if (!reset) begin
            case (select_n)
                4'hf,4'he,4'hd,4'hb,4'h7: ;
                default: fail("two active digits or unknown select");
            endcase
            if (previous_select != 4'hf && select_n != 4'hf && previous_select != select_n)
                fail("digit changed without a blank interval");
            if (segments != previous_segments && (select_n != 4'hf || previous_select != 4'hf))
                fail("segment change outside blank interval");
        end
        previous_select = select_n; previous_segments = segments;
    end

    integer frames=0, bit_index;
    reg [7:0] received;
    initial begin
        @(negedge reset);
        forever begin
            @(negedge tx); repeat (BAUD_DIV/2) @(posedge clk); #1;
            if (tx !== 0) fail("UART start");
            for (bit_index=0; bit_index<8; bit_index=bit_index+1) begin
                repeat (BAUD_DIV) @(posedge clk); #1; received[bit_index]=tx;
            end
            repeat (BAUD_DIV) @(posedge clk); #1;
            if (tx !== 1 || frames >= 3 ||
                (frames==0 && received!==8'h4f) || (frames==1 && received!==8'h4b) ||
                (frames==2 && received!==8'h0a)) fail("UART byte or stop bit");
            frames=frames+1;
        end
    end

    integer i, fd;
    reg [15:0] cpu_digits;
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1,tb);
        $dumpvars(1,dut);
        $dumpvars(1,dut.display);
        cycles(5); reset=0;
        for (i=0; i<24; i=i+1) begin
            dip=24'h000001<<i; cycles(4);
            if (leds !== dip) begin
                $display("FAIL io walking one wanted=%06h got=%06h", dip, leds);
                $finish;
            end
            dip=~(24'h000001<<i); cycles(4);
            if (leds !== dip) begin
                $display("FAIL io walking zero wanted=%06h got=%06h", dip, leds);
                $finish;
            end
        end
        $display("OBS io 48 LED patterns passed");
        dip=24'h3c1248; expect_word(16'h1248,0);
        while (dut.display.digit != 0 || dut.display.phase != 0) cycles(1);
        fd=$fopen("scan.csv","w"); if (fd==0) fail("cannot create scan.csv");
        $fdisplay(fd,"clock,select_n,segment_n");
        for (i=0; i<4*SLOT; i=i+1) begin
            $fdisplay(fd,"%0d,%01h,%02h",i,select_n,segments); cycles(1);
        end
        $fclose(fd);
        dip=24'h000123; expect_word(16'h0123,0);
        dip=24'h004567; expect_word(16'h4567,0);
        dip=24'h0089ab; expect_word(16'h89ab,0);
        dip=24'h00cdef; expect_word(16'hcdef,0);
        buttons[1]=1; cycles(2); buttons[1]=0; cycles(8);
        expect_word(16'hcdef,0);               // A short bounce leaves live view active.
        buttons[1]=1; expect_word(16'h0001,0); expect_word(16'h0001,0);
        buttons[1]=0; cycles(10); tap(1); expect_word(16'h0002,0);
        dip=24'h5a1234; cycles(4); tap(3);
        dip=24'ha5abcd; expect_word(16'h1234,0);
        if (leds !== dip) fail("live LEDs during snapshot");
        tap(0); expect_word(16'habcd,0);
        tap(2); expect_word(16'h8888,1);
        wait(frames==3);
        $display("OBS io UART=4f 4b 0a");
        tap(4); read_panel(cpu_digits,0);
        if (base_led[7:5] !== 3'b001) fail("CPU trap, bus fault or missing marker");
        if (cpu_digits !== 16'h000f) begin
            $display("FAIL io CPU display wanted=000f got=%04h",cpu_digits); $finish;
        end
        $display("PASS io 24 switches, five buttons, 16 glyphs, scan blanking, CPU=000f");
        $finish;
    end
    initial begin cycles(7000); fail("timeout"); end
endmodule
