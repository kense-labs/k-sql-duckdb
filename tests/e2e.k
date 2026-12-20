import std;
import sql_duckdb from "..";

fn main() {
    var t = sql_duckdb::ColumnTable { .. };
    assert(sql_duckdb::append_row(t, 1, 10, false));
    assert(sql_duckdb::append_row(t, 1, 25, false));
    assert(sql_duckdb::append_row(t, 1, 99, true));
    assert(sql_duckdb::append_row(t, 2, 50, false));

    let s = sql_duckdb::execute_query(t, 0, 1, 5);
    assert(s.ok && s.rc == 0 && s.matched == 2 && s.value == 35);
    let mx = sql_duckdb::execute_query(t, 3, 1, 5);
    assert(mx.ok && mx.value == 25);

    let bad = sql_duckdb::execute_query(t, 9, 1, 0);
    assert(!bad.ok && bad.rc == 1);
    assert(sql_duckdb::duckdb_diagnostic(bad.rc) == "invalid aggregation opcode");

    var t2 = sql_duckdb::ColumnTable { .. };
    assert(sql_duckdb::append_row(t2, 1, 7, false));
    let mn = sql_duckdb::execute_query(t2, 2, 1, 0);
    assert(mn.ok && mn.value == 7 && t.len == 4);
    print("E2E OK");
}
