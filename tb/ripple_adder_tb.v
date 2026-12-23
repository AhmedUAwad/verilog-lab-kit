`timescale 1ns/1ps
module ripple_adder_tb;
    reg [3:0] a, b;  reg cin;  wire [3:0] sum;  wire cout;
    integer i, errors = 0;
    reg [4:0] want;
    ripple_adder #(.N(4)) dut (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));

    initial begin
        $dumpfile("build/ripple_adder.vcd"); $dumpvars(0, ripple_adder_tb);
        for (i = 0; i < 512; i = i + 1) begin      // every possible input
            {a, b, cin} = i[8:0]; #10;
            want = a + b + cin;
            if ({cout, sum} !== want) begin
                errors = errors + 1;
                $display("%0d + %0d + %0d: got %0d, want %0d", a, b, cin, {cout, sum}, want);
            end
        end
        if (errors == 0) $display("PASS 512 checks"); else $display("FAIL %0d", errors);
        $finish;
    end
endmodule
