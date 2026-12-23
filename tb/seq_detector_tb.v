`timescale 1ns/1ps
module seq_detector_tb;
    reg clk = 0, rst = 1, din = 0;  wire found;
    reg [15:0] fixed = 16'b0101_1011_0101_1100;    // holds an overlap: 1011011
    reg [3:0] last = 0;
    integer i, checks = 0, errors = 0, hits = 0;
    seq_detector dut (.clk(clk), .rst(rst), .din(din), .found(found));
    always #5 clk = ~clk;

    initial begin
        $dumpfile("build/seq_detector.vcd"); $dumpvars(0, seq_detector_tb);
        @(negedge clk) rst = 0;
        for (i = 0; i < 500; i = i + 1) begin
            din = (i < 16) ? fixed[15 - i] : $random;
            last = {last[2:0], din};               // the reference: just remember 4 bits
            #1 checks = checks + 1;
            hits = hits + found;
            if (found !== (last == 4'b1011)) begin
                errors = errors + 1;
                $display("bit %0d: found=%b, last four bits %b", i, found, last);
            end
            @(negedge clk);
        end
        if (errors == 0) $display("PASS %0d checks, %0d matches", checks, hits);
        else $display("FAIL %0d", errors);
        $finish;
    end
endmodule
