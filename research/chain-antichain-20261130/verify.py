"""Exhaustively check the three relational characterizations through six events."""
from itertools import combinations
import json
import platform
import time

start = time.monotonic()
rows = []
for n in range(7):
    pairs = list(combinations(range(n), 2))
    valid = good = 0
    for mask in range(1 << len(pairs)):
        if time.monotonic() - start > 30:
            raise SystemExit('INCOMPLETE: time guard')
        s = [0] * n
        for k, (i, j) in enumerate(pairs):
            if mask >> k & 1:
                s[i] |= 1 << j
        if any((s[i] >> j & 1) and (s[j] & ~s[i]) for i, j in pairs):
            continue
        valid += 1
        def R(i, j): return i == j or bool(s[i] >> j & 1)
        def comp(i, j): return R(i, j) or R(j, i)
        nm = [i for i in range(n) if s[i]]
        mx = [i for i in range(n) if not s[i]]
        lower = all(comp(i, k) for i, j in pairs if R(i,j) for k in range(n))
        isolated = any(R(i,j) and not comp(i,k) and not comp(j,k) for i,j in pairs for k in range(n))
        fork = any(R(i,j) and R(k,j) and not comp(i,k) for i,j in pairs for k in range(j) if k != i)
        partition = (all(comp(i,j) for i in nm for j in nm)
                     and all(i != j and R(i,j) for i in nm for j in mx)
                     and all(not comp(i,j) for i,j in combinations(mx,2)))
        if not (lower == (not isolated and not fork) == partition):
            raise AssertionError((n, mask))
        good += lower
    rows.append(dict(n=n, candidates=1<<len(pairs), transitive_orders=valid, chain_antichain=good))
print(json.dumps(dict(result='COMPUTATION_PASS', python=platform.python_version(), max_population=6, rows=rows, total_candidates=sum(r['candidates'] for r in rows), total_orders=sum(r['transitive_orders'] for r in rows), lean='NOT_RUN'), indent=2))
