// fk_domain.v  Fin Domain top level: power-good check, state machine, MAC.
//   The MAC is held in reset whenever pg is low, so a key removal during
//   tagging aborts the computation and no tag leaves the domain.
module fk_domain #(
    parameter L = 8, NPRESS = 6, HOLD = 500, PERIOD = 200, ON = 50
) (
    input  wire            clk,
    input  wire            rst,
    input  wire            vok, iok,
    input  wire            key_in, pwd_ok, press_ok, press_bad, sign_req, sent,
    input  wire [61*L-1:0] m,
    input  wire [60:0]     key_a, key_b,   // from the secure element
    output wire            test_en,
    output wire            pg,
    output wire [2:0]      state,
    output wire            tag_valid,
    output wire [60:0]     tag
);
    wire release_keys, burn, busy, done;
    fk_powergood #(.HOLD(HOLD), .PERIOD(PERIOD), .ON(ON)) u_pg (
        .clk(clk), .rst(rst), .vok(vok), .iok(iok), .test_en(test_en), .pg(pg));
    fk_fsm #(.NPRESS(NPRESS)) u_fsm (
        .clk(clk), .rst(rst), .pg(pg), .key_in(key_in), .pwd_ok(pwd_ok),
        .press_ok(press_ok), .press_bad(press_bad), .sign_req(sign_req), .sent(sent),
        .state(state), .release_keys(release_keys), .burn(burn));
    fk_mac #(.L(L)) u_mac (
        .clk(clk), .rst(rst | ~pg), .start(release_keys), .m(m),
        .a(release_keys ? key_a : 61'd0), .b(release_keys ? key_b : 61'd0),
        .busy(busy), .done(done), .tag(tag));
    assign tag_valid = done & pg;

`ifdef FORMAL
    // ---------- auxiliary monitors ----------
    reg        init = 1'b1;
    reg [15:0] vok_run = 0, pg_run = 0;
    reg        seen_pulse_ok = 0;   // a complete clean test pulse since vok last rose
    reg        prev_test = 0, pulse_clean = 1;
    always @(posedge clk) begin
        init <= 1'b0;
        vok_run <= (rst || !vok) ? 16'd0 : (vok_run == 16'hFFFF ? vok_run : vok_run + 16'd1);
        pg_run  <= (rst || !pg)  ? 16'd0 : (pg_run  == 16'hFFFF ? pg_run  : pg_run + 16'd1);
        prev_test <= test_en;
        if (rst || !vok) begin seen_pulse_ok <= 1'b0; pulse_clean <= 1'b1; end
        else begin
            if (test_en && !prev_test) pulse_clean <= iok;
            else if (test_en) pulse_clean <= pulse_clean & iok;
            if (!test_en && prev_test && pulse_clean) seen_pulse_ok <= 1'b1;
            if (test_en && !iok) seen_pulse_ok <= 1'b0;
        end
    end
    always @(*) assume(rst == init);
    always @(posedge clk) if (!init) begin
        // PG0: power-good is never asserted while the pin voltage is below Vg
        assert(!pg || vok);
        // PG1: power-good only after the full hold time of valid voltage
        assert(!pg || vok_run >= HOLD);
        // PG2: power-good only after a complete test pulse drew enough current
        assert(!pg || seen_pulse_ok);
        // P1: a tag leaves the domain only while powered
        assert(!tag_valid || pg);
        // P1b: a tag needs power held for the whole computation
        assert(!tag_valid || pg_run >= L + 1);
        // P5: loss of power returns the state machine to OFF or POWER_CHECK
        if ($past(!pg && !rst)) assert(state == 3'd0 || state == 3'd1);
        // keys are released only in SIGN with power present
        assert(!release_keys || (pg && state == 3'd4));
        // non-vacuity: a tag can actually be produced
        cover(tag_valid);
    end
`endif
endmodule
