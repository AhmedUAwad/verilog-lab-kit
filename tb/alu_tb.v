`timescale 1ns/1ps
module alu_tb;
    reg [7:0] a, b, want;  reg [2:0] op;  wire [7:0] y;  wire zero;
    integer i, checks = 0, errors = 0;
    alu #(.N(8)) dut (.a(a), .b(b), .op(op), .y(y), .zero(zero));

    task check;
        begin
            case (op)
                0: want = a + b;   1: want = a - b;
                2: want = a & b;   3: want = a | b;
                4: want = a ^ b;   5: want = (a < b) ? 1 : 0;
                6: want = a << 1;  7: want = a >> 1;
            endcase
            #10 checks = checks + 1;
            if (y !== want || zero !== (want == 0)) begin
                errors = errors + 1;
                $display("op=%0d a=%h b=%h: got %h, want %h", op, a, b, y, want);
            end
        end
    endtask

    initial begin
        $dumpfile("build/alu.vcd"); $dumpvars(0, alu_tb);
        for (i = 0; i < 8; i = i + 1) begin        // corner cases first
            op = i;
            a = 8'h00; b = 8'h00; check;
            a = 8'hFF; b = 8'h01; check;
            a = 8'h01; b = 8'hFF; check;
            a = 8'h80; b = 8'h80; check;
        end
        for (i = 0; i < 2000; i = i + 1) begin     // then random ones
            a = $random; b = $random; op = $random; check;
        end
        if (errors == 0) $display("PASS %0d checks", checks); else $display("FAIL %0d", errors);
        $finish;
    end
endmodule
