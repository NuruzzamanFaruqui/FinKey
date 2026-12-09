function ok = fk_bank_verify(bank, M, counter, tag, confirmed)
%FK_BANK_VERIFY  Vectorised Bank Gate check for a batch of packets.
%   bank.pool  : the bank's mirror pool (a, b, used)
%   bank.last  : highest committed code number
%   bank.window: look-ahead window
%   bank.gatePowered : official FinKey inserted (logical)
if nargin < 5, confirmed = false(size(counter)); end
counter = double(reshape(counter, 1, []));
tag = reshape(tag, 1, []);
N = numel(counter);
codeValid = counter >= 1 & counter <= bank.pool.n & ...
            counter <= bank.last + bank.window;
codeUnused = false(1, N);
tagValid = false(1, N);
idx = find(codeValid);
codeUnused(idx) = ~bank.pool.used(counter(idx));
chk = idx(codeUnused(idx));
if ~isempty(chk)
    c = counter(chk);
    tTrue = mac_poly(M(:, chk), bank.pool.a(c), bank.pool.b(c));
    tagValid(chk) = tTrue == tag(chk);
end
high = double(M(7, :)) == 1;
ok = fk_bank_accept(bank.gatePowered, codeValid, codeUnused, tagValid, ...
                    high, reshape(confirmed, 1, []));
end
