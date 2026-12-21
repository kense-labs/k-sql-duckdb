namespace sql_duckdb_core;

import std;

inline fn clamp_rows(n: i64, cap: i64) -> i64 {
    if n < 0 { return 0; }
    if n > cap { return cap; }
    return n;
}

inline fn agg_step(op: i64, acc: i64, count: i64, val: i64) -> i64 {
    if op == 0 { return acc + val; }
    if op == 1 { return count + 1; }
    if op == 2 { return if count == 0 || val < acc { val } else { acc }; }
    return if count == 0 || val > acc { val } else { acc };
}
