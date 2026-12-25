`timescale 1ns/1ps
module tb_mac;
    localparam L = 8, N = 1001;
    reg clk = 0, rst = 1, start = 0;
    reg [61*L-1:0] m; reg [60:0] a, b;
    wire busy, done; wire [60:0] tag;
    reg [488+64+64+64-1:0] mem [0:N-1];
    reg [487:0] mv; reg [63:0] av, bv, tv;
    integer i, errs = 0, cyc, maxcyc = 0;
    fk_mac #(.L(L)) dut(.clk(clk), .rst(rst), .start(start), .m(m), .a(a), .b(b),
                        .busy(busy), .done(done), .tag(tag));
    always #5 clk = ~clk;
    initial begin
        $readmemh("tb/vectors.hex", mem);
        repeat (2) @(posedge clk); rst = 0;
        for (i = 0; i < N; i = i + 1) begin
            {mv, av, bv, tv} = mem[i];
            m = mv; a = av[60:0]; b = bv[60:0];
            @(negedge clk) start = 1; @(negedge clk) start = 0; cyc = 1;
            while (!done) begin @(negedge clk); cyc = cyc + 1; end
            if (cyc > maxcyc) maxcyc = cyc;
            if (tag !== tv[60:0]) begin errs = errs + 1;
                if (errs < 5) $display("MISMATCH %0d got %h exp %h", i, tag, tv[60:0]); end
        end
        $display("fk_mac: %0d vectors, %0d mismatches, latency %0d cycles", N, errs, maxcyc);
        $finish;
    end
endmodule
