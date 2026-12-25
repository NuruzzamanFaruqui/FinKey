function z = fk_submod(x, y)
%FK_SUBMOD  (x - y) mod p for uint64 arrays with x, y < p.
p = fk_p();
z = fk_red(x + (p - y));
end
