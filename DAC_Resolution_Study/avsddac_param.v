module avsddac_param #(
    parameter integer WIDTH = 10
)(
    output real OUT,
    input wire [WIDTH-1:0] D,
    input real VREFH,
    input real VREFL
);

    wire [WIDTH:0] Dext;
    localparam real MAX_CODE = (2.0 ** WIDTH) - 1.0;

    assign Dext = {1'b0, D};

    assign OUT = VREFL +
                 ($itor(Dext) / MAX_CODE) * (VREFH - VREFL);

endmodule
