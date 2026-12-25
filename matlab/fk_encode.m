function M = fk_encode(acct, payee, cents, counter, tms, high)
%FK_ENCODE  Encode transactions into L = 8 message blocks (each < p).
%   Inputs are column or row vectors of equal length N. Output: 8-by-N uint64.
N = numel(counter);
M = zeros(8, N, 'uint64');
M(1, :) = uint64(reshape(acct, 1, []));      % account id
M(2, :) = uint64(reshape(payee, 1, []));     % payee id
M(3, :) = uint64(reshape(cents, 1, []));     % amount in cents
M(4, :) = uint64(reshape(counter, 1, []));   % one-time code number
M(5, :) = uint64(36);                        % currency code (AUD = 036)
M(6, :) = uint64(reshape(tms, 1, []));       % timestamp (ms)
M(7, :) = uint64(reshape(high, 1, []));      % high-value tier flag
M(8, :) = uint64(0x46696E4B6579);   % domain-separation constant ("FinKey")
end
