function [s, presses, out] = fk_fsm_step(s, presses, ev, nPress, powered, mutation)
%FK_FSM_STEP  The Fin Domain state machine (one transition).
%   States: 0 OFF, 1 POWER_CHECK, 2 PASSWORD, 3 PATTERN, 4 SIGN, 5 SEND
%   out: 0 nothing, 1 tag produced, 2 packet sent, 3 code burned (abort)
%   'mutation' deliberately breaks one rule so the model checker can show
%   it detects the fault ('none' for the real design).
if nargin < 6, mutation = 'none'; end
out = 0;
if any(strcmp(ev, {'key_out', 'pg_down'}))
    if ~contains(mutation, 'no_brownout')
        s = 0;  presses = 0;
    end
    return
end
switch s
    case 0
        if strcmp(ev, 'key_in'), s = 1; end
    case 1
        if strcmp(ev, 'pg_up'), s = 2; end
    case 2
        if strcmp(ev, 'pwd_ok'), s = 3; presses = 0; end
    case 3
        if strcmp(ev, 'press_ok')
            presses = presses + 1;
            if presses >= nPress, s = 4; end
        elseif strcmp(ev, 'press_bad')
            s = 2;  presses = 0;  out = 3;
        end
    case 4
        if strcmp(ev, 'sign')
            if powered || contains(mutation, 'no_power_guard')
                s = 5;  out = 1;
            else
                s = 0;  presses = 0;
            end
        end
    case 5
        if strcmp(ev, 'sent'), s = 2; presses = 0; out = 2; end
end
end
