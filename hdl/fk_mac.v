// fk_mac.v  One-time polynomial MAC over GF(2^61 - 1), Horner form.
//   t = ( sum_{j=1..L} m_j * a^j + b ) mod p,  p = 2^61 - 1
//   One modular multiply per clock: acc <- (acc + m_j) * a, j = L..1,
//   then t = acc + b. Matches matlab/mac_poly.m bit for bit.
module fk_mac #(parameter L = 8) (
    input  wire              clk,
    input  wire              rst,
    input  wire              start,      // pulse: latch m, a, b and begin
    input  wire [61*L-1:0]   m,          // m_1 in bits [60:0], m_L at the top
    input  wire [60:0]       a,
    input  wire [60:0]       b,
    output reg               busy,
    output reg               done,       // one-cycle pulse with valid tag
    output reg  [60:0]       tag
);
    localparam [60:0] P = 61'h1FFF_FFFF_FFFF_FFFF;

    function [60:0] addmod(input [60:0] x, input [60:0] y);
        reg [61:0] s;
        begin
            s = {1'b0, x} + {1'b0, y};
            if (s >= {1'b0, P}) s = s - {1'b0, P};
            addmod = s[60:0];
        end
    endfunction

    function [60:0] mulmod(input [60:0] x, input [60:0] y);
        reg [121:0] pr;
        reg [61:0]  r1;
        begin
            pr = x * y;                                  // < 2^122
            r1 = {1'b0, pr[60:0]} + {1'b0, pr[121:61]};  // < 2^62
            r1 = {1'b0, r1[60:0]} + {61'b0, r1[61]};
            if (r1 >= {1'b0, P}) r1 = r1 - {1'b0, P};
            mulmod = r1[60:0];
        end
    endfunction

    reg [61*L-1:0] mr;
    reg [60:0]     ar, br, acc;
    reg [$clog2(L+1)-1:0] j;      // blocks still to absorb

    always @(posedge clk) begin
        if (rst) begin
            busy <= 1'b0;  done <= 1'b0;  tag <= 61'd0;
            acc  <= 61'd0; j <= 0;
        end else begin
            done <= 1'b0;
            if (start && !busy) begin
                mr <= m;  ar <= a;  br <= b;
                acc <= 61'd0;  j <= L;  busy <= 1'b1;
            end else if (busy) begin
                if (j != 0) begin
                    acc <= mulmod(addmod(acc, mr[61*j-1 -: 61]), ar);
                    j <= j - 1'b1;
                end else begin
                    tag  <= addmod(acc, br);
                    done <= 1'b1;
                    busy <= 1'b0;
                    ar <= 61'd0;  br <= 61'd0;   // one-time keys erased after use
                end
            end
        end
    end
endmodule
