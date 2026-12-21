namespace sql_duckdb;

import std;
import .internal.sql_duckdb_core;

struct ColumnTable {
    len:     i64      = 0,
    grp:     i64[32]  = [0; 32],
    val:     i64[32]  = [0; 32],
    is_null: bool[32] = [false; 32],
}

struct QueryResult {
    ok:      bool = false,
    rc:      i64  = 0,
    matched: i64  = 0,
    value:   i64  = 0,
}

inline fn duckdb_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid aggregation opcode"; }
    if rc == 2 { return "empty column table"; }
    if rc == 3 { return "no non-null matching rows"; }
    return "table capacity exceeded";
}

inline fn append_row(tbl: ColumnTable&, grp: i64, val: i64, is_null: bool) -> bool {
    if tbl.len < 0 || tbl.len >= 32 { return false; }
    let i = tbl.len;
    tbl.grp[(i) & 31] = grp;
    tbl.val[(i) & 31] = val;
    tbl.is_null[(i) & 31] = is_null;
    tbl.len = i + 1;
    return true;
}

// op: 0=SUM, 1=COUNT, 2=MIN, 3=MAX; filters rows where grp == target_grp and val >= min_val
inline fn execute_query(tbl: ColumnTable&, op: i64, target_grp: i64, min_val: i64) -> QueryResult {
    if op < 0 || op > 3 || tbl.len <= 0 {
        let rc = if op < 0 || op > 3 { 1 } else { 2 };
        return QueryResult { ok: false, rc: rc, matched: 0, value: 0 };
    }
    let n = sql_duckdb_core::clamp_rows(tbl.len, 32);
    var acc: i64 = 0;
    var cnt: i64 = 0;
    for i in 0..n {
        if !tbl.is_null[(i) & 31] && tbl.grp[(i) & 31] == target_grp && tbl.val[(i) & 31] >= min_val {
            acc = sql_duckdb_core::agg_step(op, acc, cnt, tbl.val[(i) & 31]);
            cnt += 1;
        }
    }
    if cnt == 0 {
        return QueryResult { ok: false, rc: 3, matched: 0, value: 0 };
    }
    return QueryResult { ok: true, rc: 0, matched: cnt, value: acc };
}
