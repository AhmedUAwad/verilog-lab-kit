// Lab 3: small ALU. Every case is covered, so no latch is inferred.
module alu #(parameter N = 8) (
    input  wire [N-1:0] a, b,
    input  wire [2:0]   op,
    output reg  [N-1:0] y,
    output wire         zero
);
    localparam ADD = 3'd0, SUB = 3'd1, AND = 3'd2, OR  = 3'd3,
               XOR = 3'd4, SLT = 3'd5, SHL = 3'd6, SHR = 3'd7;

    always @(*) begin
        case (op)
            ADD: y = a + b;
            SUB: y = a - b;
            AND: y = a & b;
            OR:  y = a | b;
            XOR: y = a ^ b;
            SLT: y = {{(N-1){1'b0}}, (a < b)};   // unsigned compare
            SHL: y = a << 1;
            SHR: y = a >> 1;
        endcase
    end

    assign zero = (y == {N{1'b0}});
endmodule
