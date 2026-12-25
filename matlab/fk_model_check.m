function R = fk_model_check(mutation)
%FK_MODEL_CHECK  Exhaustive explicit-state model checking of the FinKey
%   protocol. Explores every reachable state under every interleaving of
%   user, official, network and attacker events (breadth-first search),
%   using the same Fin Domain transition function (fk_fsm_step) and the same
%   bank commit rule (fk_bank_accept) as the simulation.
%
%   Properties checked at every transition:
%   P1 commit => the tag was produced while the user's Fin Pins were powered
%   P2 commit => the Bank Gate was powered by an official FinKey
%   P3 commit of a high-value payment => official confirmation
%   P4 no code number is committed twice
%   P5 key removed => Fin Domain is OFF in the same step
%
%   mutation: 'none' for the real design, or one deliberate fault
%   ('no_power_guard','no_counter','no_gate','no_confirm','no_brownout',
%   'no_tag_check') to show the checker catches it.
%#ok<*AGROW>  successor lists are small and built per state
if nargin < 1, mutation = 'none'; end
tic;
np = 2;   % presses per transaction in the abstract model
C  = 2;   % one-time codes in the abstract model
% state: [us presses uk gk next pkt(1:C) conf(1:C) used(1:C) sigP(1:C)]
iUS=1; iPR=2; iUK=3; iGK=4; iNX=5;
iPK = 6:5+C; iCF = 6+C:5+2*C; iUS2 = 6+2*C:5+3*C; iSP = 6+3*C:5+4*C;
s0 = zeros(1, 5 + 4*C);  s0(iNX) = 1;

key = @(s) sprintf('%d,', s);
seen = containers.Map('KeyType', 'char', 'ValueType', 'logical');
seen(key(s0)) = true;
queue = {s0};  head = 1;
viol = zeros(1, 5);  nTrans = 0;  nCommit = 0;
witness = cell(1, 5);

    function push(s)
        k = key(s);
        if ~isKey(seen, k)
            seen(k) = true;
            queue{end + 1} = s;
        end
    end

    function s2 = fsm(s, ev)
        [s2u, pr, ~] = fk_fsm_step(s(iUS), s(iPR), ev, np, s(iUK) == 1, mutation);
        s2 = s;  s2(iUS) = s2u;  s2(iPR) = pr;
    end

while head <= numel(queue)
    s = queue{head};  head = head + 1;
    succ = {};
    % ---- user key and Fin Domain events ----
    if s(iUK) == 0
        t = fsm(s, 'key_in');  t(iUK) = 1;  succ{end+1} = t;
    else
        t = fsm(s, 'key_out');  t(iUK) = 0;
        if t(iUS) ~= 0, viol(5) = viol(5) + 1; witness{5} = t; end
        succ{end+1} = t;
        succ{end+1} = fsm(s, 'pg_up');
    end
    succ{end+1} = fsm(s, 'pwd_ok');
    succ{end+1} = fsm(s, 'press_ok');
    succ{end+1} = fsm(s, 'press_bad');
    succ{end+1} = fsm(s, 'sent');
    % signing produces an authentic packet for the next unused code
    if s(iUS) == 4 && s(iNX) <= C
        [su, pr, out] = fk_fsm_step(s(iUS), s(iPR), 'sign', np, s(iUK) == 1, mutation);
        for hi = 1:2
            t = s;  t(iUS) = su;  t(iPR) = pr;
            if out == 1
                c = s(iNX);
                t(iPK(c)) = hi;              % 1 low value, 2 high value
                t(iSP(c)) = s(iUK);          % was the user's key powering it?
                t(iNX) = c + 1;
            end
            succ{end+1} = t;
        end
    end
    % ---- official key and confirmation ----
    t = s;  t(iGK) = 1 - s(iGK);  succ{end+1} = t;
    for c = 1:C
        if s(iGK) == 1 && s(iCF(c)) == 0
            t = s;  t(iCF(c)) = 1;  succ{end+1} = t;
        end
    end
    % ---- bank processes a packet: authentic copy (original or replay) or
    %      an attacker forgery (low or high value, invalid tag) ----
    for c = 1:C
        cand = [];
        if s(iPK(c)) > 0, cand = [cand; 1, s(iPK(c)) == 2]; end
        cand = [cand; 0, 0; 0, 1];
        for r = 1:size(cand, 1)
            authentic = cand(r, 1) == 1;  high = cand(r, 2) == 1;
            gate = s(iGK) == 1;  unused = s(iUS2(c)) == 0;
            tagOK = authentic;  conf = s(iCF(c)) == 1;
            if contains(mutation, 'no_counter'),   unused = true; end
            if contains(mutation, 'no_gate'),      gate = true;   end
            if contains(mutation, 'no_confirm'),   conf = true;   end
            if contains(mutation, 'no_tag_check'), tagOK = true;  end
            if fk_bank_accept(gate, true, unused, tagOK, high, conf)
                nCommit = nCommit + 1;
                t = s;  t(iUS2(c)) = 1;
                if ~(authentic && s(iSP(c)) == 1), viol(1) = viol(1) + 1; witness{1} = s; end
                if s(iGK) ~= 1,                    viol(2) = viol(2) + 1; witness{2} = s; end
                if high && s(iCF(c)) ~= 1,         viol(3) = viol(3) + 1; witness{3} = s; end
                if s(iUS2(c)) == 1,                viol(4) = viol(4) + 1; witness{4} = s; end
                succ{end+1} = t;
            end
        end
    end
    for j = 1:numel(succ)
        nTrans = nTrans + 1;
        push(succ{j});
    end
end
R.mutation = mutation;
R.states = seen.Count;
R.transitions = nTrans;
R.commits = nCommit;
R.violations = viol;           % [P1 P2 P3 P4 P5]
R.holds = viol == 0;
R.witness = witness;
R.seconds = toc;
end
