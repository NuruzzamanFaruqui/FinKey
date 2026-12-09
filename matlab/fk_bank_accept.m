function ok = fk_bank_accept(gatePowered, codeValid, codeUnused, tagValid, high, confirmed)
%FK_BANK_ACCEPT  The Bank Gate's commit rule, shared by the simulation and
%   the model checker so both test exactly the same logic.
%   A payment commits only if the gate is physically powered by an official
%   FinKey, the code is in range and unused, the one-time tag verifies, and
%   high-value payments carry an official confirmation.
ok = gatePowered & codeValid & codeUnused & tagValid & (~high | confirmed);
end
