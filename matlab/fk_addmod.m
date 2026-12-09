function z = fk_addmod(x, y)
%FK_ADDMOD  (x + y) mod p for uint64 arrays with x, y < p.
z = fk_red(x + y);
end
