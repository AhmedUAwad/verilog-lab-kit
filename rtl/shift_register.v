// Lab 5: shift register with parallel load. The serial input enters at bit 0.
module shift_register #(parameter N = 8) (
    input  wire         clk, rst, load, shift, sin,
    input  wire [N-1:0] d,
    output reg  [N-1:0] q,
    output wire         sout
);
    assign sout = q[N-1];

    always @(posedge clk)
        if (rst)        q <= {N{1'b0}};
        else if (load)  q <= d;            // load wins over shift
        else if (shift) q <= {q[N-2:0], sin};
endmodule
