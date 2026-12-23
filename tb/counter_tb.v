`timescale 1ns/1ps
module counter_tb;
    reg clk = 0, rst = 1, en = 0;  wire [3:0] q;  wire tick;
    integer i, model = 0, checks = 0, errors = 0;
    counter #(.MOD(10), .W(4)) dut (.clk(clk), .rst(rst), .en(en), .q(q), .tick(tick));
    always #5 clk = ~clk;

    initial begin
        $dumpfile("build/counter.vcd"); $dumpvars(0, counter_tb);
        @(negedge clk) rst = 0; en = 1;            // drive on the falling edge
        for (i = 0; i < 60; i = i + 1) begin
            if (i >= 25) en = $random;             // first count freely, then pause at random
            rst = (i == 45);                       // one reset in the middle
            #1 checks = checks + 1;
            if (q !== model || tick !== (en && model == 9)) begin
                errors = errors + 1;
                $display("cycle %0d: q=%0d tick=%b, want q=%0d", i, q, tick, model);
            end
            @(posedge clk);
            if (rst) model = 0; else if (en) model = (model + 1) % 10;
            @(negedge clk);
        end
        if (errors == 0) $display("PASS %0d checks", checks); else $display("FAIL %0d", errors);
        $finish;
    end
endmodule
