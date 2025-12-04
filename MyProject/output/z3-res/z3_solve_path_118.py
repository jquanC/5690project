import z3

a = z3.Int('a')
b = z3.Int('b')
c = z3.Int('c')
d = z3.Int('d')

s = z3.Solver()
s.add(z3.Not((a > b)))
s.add(z3.Not((c == 50)))
s.add((d == a))
s.add(z3.Not((a > 0)))
s.add((d < a))
s.add(z3.Not((a == b)))
s.add(z3.Not((c >= 100)))

if s.check() == z3.sat:
    m = s.model()
    print('SATISFIABLE')
    # 输出模型（变量赋值）
    result = {}
    result['a'] = m[a].as_long() if m[a] is not None else None
    result['b'] = m[b].as_long() if m[b] is not None else None
    result['c'] = m[c].as_long() if m[c] is not None else None
    result['d'] = m[d].as_long() if m[d] is not None else None
    import json; print(json.dumps(result))
else:
    print('UNSATISFIABLE')
