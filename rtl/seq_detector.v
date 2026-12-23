// Lab 6: Mealy detector for the bit pattern 1011. Overlaps count.
module seq_detector (
    input  wire clk, rst, din,
    output wire found
);
    // Each state names the useful part of the pattern seen so far.
    localparam S0 = 2'd0, S1 = 2'd1, S10 = 2'd2, S101 = 2'd3;
    reg [1:0] state, next;

    always @(*) begin
        case (state)
            S0:   next = din ? S1   : S0;
            S1:   next = din ? S1   : S10;
            S10:  next = din ? S101 : S0;
            S101: next = din ? S1   : S10;
        endcase
    end

    always @(posedge clk)
        if (rst) state <= S0;
        else     state <= next;

    assign found = (state == S101) & din;
endmodule
