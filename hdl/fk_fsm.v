// fk_fsm.v  Fin Domain state machine (matches matlab/fk_fsm_step.m).
//   States: OFF, POWER_CHECK, PASSWORD, PATTERN, SIGN, SEND.
//   Events arrive as one-cycle pulses. pg low forces OFF from any state.
module fk_fsm #(parameter NPRESS = 6) (
    input  wire clk,
    input  wire rst,
    input  wire pg,
    input  wire key_in, pwd_ok, press_ok, press_bad, sign_req, sent,
    output reg  [2:0] state,
    output wire release_keys,   // secure element may release (a_i, b_i)
    output reg  burn            // code burned after a wrong press
);
    localparam OFF = 3'd0, PCHK = 3'd1, PWD = 3'd2, PAT = 3'd3, SIGN = 3'd4, SEND = 3'd5;
    reg [$clog2(NPRESS+1)-1:0] presses;

    assign release_keys = (state == SIGN) & sign_req & pg;

    always @(posedge clk) begin
        burn <= 1'b0;
        if (rst || !pg && state != OFF && state != PCHK) begin
            state <= OFF;  presses <= 0;
        end else begin
            case (state)
                OFF:  if (key_in) state <= PCHK;
                PCHK: if (pg) state <= PWD;
                PWD:  if (pwd_ok) begin state <= PAT; presses <= 0; end
                PAT:  if (press_bad) begin state <= PWD; presses <= 0; burn <= 1'b1; end
                      else if (press_ok) begin
                          presses <= presses + 1'b1;
                          if (presses + 1 >= NPRESS) state <= SIGN;
                      end
                SIGN: if (sign_req) state <= SEND;     // tag released this cycle
                SEND: if (sent) begin state <= PWD; presses <= 0; end
                default: state <= OFF;
            endcase
        end
    end
endmodule
