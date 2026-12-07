module avsddac_6bit_round (
    output real OUT,
    input wire [9:0] D,
    input real VREFH,
    input real VREFL
);

    integer q_round;
    real OUT;

    always @(*) begin
        // Scale the 10-bit input to 6-bit range and round
        q_round = (D * 63 + 511) / 1023;

        // Convert the rounded code to analog voltage
        OUT = VREFL +
              (q_round / 63.0) * (VREFH - VREFL);
    end

endmodule
