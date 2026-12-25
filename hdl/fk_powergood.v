// fk_powergood.v  Digital part of the Fin Pin power-good check.
//   vok : comparator output, pin voltage >= Vg
//   iok : comparator output, test-load current >= Ig
//   Asserts pg only after vok has held for HOLD cycles AND the most recent
//   test pulse kept iok high throughout. Any vok drop clears pg at once
//   (brown-out), and the next assertion needs a fresh hold and test pulse.
module fk_powergood #(
    parameter HOLD   = 500,   // hold time in cycles (5 ms at 100 kHz)
    parameter PERIOD = 200,   // test-load period in cycles (2 ms)
    parameter ON     = 50     // test-load pulse width in cycles (0.5 ms)
) (
    input  wire clk,
    input  wire rst,
    input  wire vok,
    input  wire iok,
    output wire test_en,      // drives the switched test load
    output wire pg
);
    reg [$clog2(PERIOD)-1:0] ph;
    reg [$clog2(HOLD+1)-1:0] hold;
    reg pulse_ok, test_passed, pg_r;

    assign test_en = (ph < ON);
    assign pg = pg_r & vok;     // combinational brown-out: pg falls with vok

    always @(posedge clk) begin
        if (rst) begin
            ph <= 0; hold <= 0; pulse_ok <= 1'b1; test_passed <= 1'b0; pg_r <= 1'b0;
        end else begin
            ph <= (ph == PERIOD - 1) ? 0 : ph + 1'b1;
            if (!vok) begin
                hold <= 0;  test_passed <= 1'b0;  pg_r <= 1'b0;  pulse_ok <= 1'b1;
            end else begin
                if (hold < HOLD) hold <= hold + 1'b1;
                if (test_en) begin
                    pulse_ok <= (ph == 0) ? iok : (pulse_ok & iok);
                    if (!((ph == 0) ? iok : (pulse_ok & iok))) begin
                        test_passed <= 1'b0;  pg_r <= 1'b0;
                    end
                end else if (ph == ON) begin
                    test_passed <= pulse_ok;           // pulse just ended
                end
                pg_r <= (hold >= HOLD) & test_passed & !(test_en & !iok);
            end
        end
    end
endmodule
