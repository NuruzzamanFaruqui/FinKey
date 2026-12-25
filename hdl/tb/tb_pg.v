`timescale 1us/1ns
module tb_pg;
    parameter N = 2400;
    reg clk = 0, rst = 1; reg vok = 0, iok = 1;
    wire test_en, pg;
    reg [1:0] stim [0:N-1];
    integer k, f;
    fk_powergood #(.HOLD(500), .PERIOD(200), .ON(50)) dut(.clk(clk), .rst(rst), .vok(vok), .iok(iok), .test_en(test_en), .pg(pg));
    always #5 clk = ~clk;
    initial begin
        $readmemb(`STIM, stim);
        f = $fopen(`OUT, "w");
        @(posedge clk); #1 rst = 0;
        for (k = 0; k < N; k = k + 1) begin
            vok = stim[k][1]; iok = stim[k][0];
            #1 $fwrite(f, "%0d %0d\n", test_en, pg);   // combinational pg for this cycle
            @(posedge clk); #1;
        end
        $fclose(f); $finish;
    end
endmodule
