function on = fk_test_schedule(P, t, phase)
%FK_TEST_SCHEDULE  Test-load pulses: on for testOn every testPeriod.
if nargin < 3, phase = 0; end
on = mod(t + phase, P.testPeriod) < P.testOn;
end
