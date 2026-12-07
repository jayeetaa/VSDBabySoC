`timescale 1ns / 1ps

module dac_param_tb;

    reg [9:0] RV_TO_DAC;
    real VREFH;
    real VREFL;

    wire real OUT10;
    wire real OUT8;
    wire real OUT6;

    // 10-bit DAC: use all input bits
    avsddac_param #(.WIDTH(10)) dac10 (
        .OUT(OUT10),
        .D(RV_TO_DAC[9:0]),
        .VREFH(VREFH),
        .VREFL(VREFL)
    );

    // 8-bit DAC: use the upper 8 bits
    avsddac_param #(.WIDTH(8)) dac8 (
        .OUT(OUT8),
        .D(RV_TO_DAC[9:2]),
        .VREFH(VREFH),
        .VREFL(VREFL)
    );

    // 6-bit DAC: use the upper 6 bits
    avsddac_param #(.WIDTH(6)) dac6 (
        .OUT(OUT6),
        .D(RV_TO_DAC[9:4]),
        .VREFH(VREFH),
        .VREFL(VREFL)
    );

    initial begin
        $dumpfile("DAC_Resolution_Study/dac_param.vcd");
        $dumpvars(0, dac_param_tb);

        VREFL = 0.0;
        VREFH = 3.3;
        RV_TO_DAC = 0;

        $display("RV_TO_DAC | OUT10(V) | OUT8(V) | OUT6(V)");

        #10;
        $display("%h | %0.9f | %0.9f | %0.9f",
                 RV_TO_DAC, OUT10, OUT8, OUT6);

        RV_TO_DAC = 10'd1;
        #10;
        $display("%h | %0.9f | %0.9f | %0.9f",
                 RV_TO_DAC, OUT10, OUT8, OUT6);

        RV_TO_DAC = 10'd16;
        #10;
        $display("%h | %0.9f | %0.9f | %0.9f",
                 RV_TO_DAC, OUT10, OUT8, OUT6);

        RV_TO_DAC = 10'd256;
        #10;
        $display("%h | %0.9f | %0.9f | %0.9f",
                 RV_TO_DAC, OUT10, OUT8, OUT6);

        RV_TO_DAC = 10'd512;
        #10;
        $display("%h | %0.9f | %0.9f | %0.9f",
                 RV_TO_DAC, OUT10, OUT8, OUT6);

        RV_TO_DAC = 10'd1023;
        #10;
        $display("%h | %0.9f | %0.9f | %0.9f",
                 RV_TO_DAC, OUT10, OUT8, OUT6);

        #10;
        $finish;
    end

endmodule
