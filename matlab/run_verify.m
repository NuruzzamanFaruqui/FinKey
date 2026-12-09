function R = run_verify()
%RUN_VERIFY  Model-check the real design (P1-P5), then six deliberately
%   broken designs to show the checker detects each fault.
muts = {'none', 'no_counter', 'no_gate', 'no_confirm', 'no_tag_check', ...
        'no_brownout', 'no_brownout+no_power_guard'};
for k = 1:numel(muts)
    r = fk_model_check(muts{k});
    R(k) = r; %#ok<AGROW>
    fprintf('%-28s states %6d  transitions %8d  violations [%s]  %.1f s\n', ...
        muts{k}, r.states, r.transitions, num2str(r.violations), r.seconds);
end
end
