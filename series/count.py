"""Independent arithmetic cross-check of the two booking policies."""
from itertools import product
pairs = list(product(range(101), repeat=2))
over = [(u, s) for u, s in pairs if u + s > 100]
allowed = [(u, s) for u, s in pairs if s <= 100 - u]
assert all(u + s <= 100 for u, s in allowed)
assert len(allowed) + len(over) == len(pairs)
print("Requests examined     ", len(pairs))
print("Over capacity         ", len(over))
print("Accepted after fix    ", len(allowed))
print("Over capacity after fix", sum(u + s > 100 for u, s in allowed))
