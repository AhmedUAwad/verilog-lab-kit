`timescale 1ns/1ps
module full_adder_tb;
    reg a, b, cin;  wire sum, cout;
    integer i, errors = 0;
    full_adder dut (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));

    initial begin
        $dumpfile("build/full_adder.vcd"); $dumpvars(0, full_adder_tb);
        for (i = 0; i < 8; i = i + 1) begin
            {a, b, cin} = i[2:0]; #10;
            if ({cout, sum} !== a + b + cin) begin
                errors = errors + 1;
                $display("a=%b b=%b cin=%b: got %b%b", a, b, cin, cout, sum);
            end
        end
        if (errors == 0) $display("PASS 8 checks"); else $display("FAIL %0d", errors);
        $finish;
    end
endmodule
