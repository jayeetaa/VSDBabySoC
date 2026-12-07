`timescale 1ns / 1ps

module dac_6bit_round_tb;

    reg [9:0] D;
    real VREFH;
    real VREFL;
    real ideal_out;
    real error;
    wire real OUT;

    integer i;
    integer fd;

    avsddac_6bit_round dut (
        .OUT(OUT),
        .D(D),
        .VREFH(VREFH),
        .VREFL(VREFL)
    );

    initial begin
        $dumpfile("DAC_Resolution_Study/dac_6bit_round.vcd");
        $dumpvars(0, dac_6bit_round_tb);

        fd = $fopen("DAC_Resolution_Study/dac_6bit_round.csv", "w");
        $fdisplay(fd, "code,ideal_V,rounded_V,error_V");

        VREFL = 0.0;
        VREFH = 3.3;

        for (i = 0; i <= 1023; i = i + 1) begin
            D = i;
            #1;

            ideal_out = 3.3 * i / 1023.0;
            error = OUT - ideal_out;

            $fdisplay(fd, "%0d,%.12f,%.12f,%.12f",
                      i, ideal_out, OUT, error);
        end

        $fclose(fd);
        $display("Completed full 1024-code rounding test.");
        $finish;
    end

endmodule
