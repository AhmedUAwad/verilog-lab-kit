`timescale 1ns/1ps
module shift_register_tb;
    reg clk = 0, rst = 1, load = 0, shift = 0, sin = 0;
    reg [7:0] d = 0, model = 0;  wire [7:0] q;  wire sout;
    integer i, checks = 0, errors = 0;
    shift_register #(.N(8)) dut (.clk(clk), .rst(rst), .load(load), .shift(shift),
                                 .sin(sin), .d(d), .q(q), .sout(sout));
    always #5 clk = ~clk;

    initial begin
        $dumpfile("build/shift_register.vcd"); $dumpvars(0, shift_register_tb);
        @(negedge clk);
        for (i = 0; i < 300; i = i + 1) begin
            rst = (i == 0) || (i == 150);
            load = ($random & 7) == 0;  shift = $random;  sin = $random;  d = $random;
            @(posedge clk);
            if (rst) model = 0; else if (load) model = d;
            else if (shift) model = {model[6:0], sin};
            @(negedge clk) checks = checks + 1;
            if (q !== model || sout !== model[7]) begin
                errors = errors + 1;
                $display("cycle %0d: q=%b, want %b", i, q, model);
            end
        end
        if (errors == 0) $display("PASS %0d checks", checks); else $display("FAIL %0d", errors);
        $finish;
    end
endmodule
