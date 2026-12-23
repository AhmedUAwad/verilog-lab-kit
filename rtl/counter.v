// Lab 4: modulo-MOD up counter with enable and synchronous reset.
module counter #(parameter MOD = 10, parameter W = 4) (
    input  wire         clk, rst, en,
    output reg  [W-1:0] q,
    output wire         tick
);
    wire last = (q == MOD - 1);
    assign tick = en & last;      // high in the cycle before the wrap

    always @(posedge clk)
        if (rst)     q <= {W{1'b0}};
        else if (en) q <= last ? {W{1'b0}} : q + 1'b1;
endmodule
