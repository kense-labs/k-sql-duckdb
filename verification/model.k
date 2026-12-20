import std;
import sql_duckdb from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for op in 0..5 {
        for min_v in 0..3 {
            for mask in 0..8 {
                var t = sql_duckdb::ColumnTable { .. };
                let n0 = (mask & 1) != 0;
                let n1 = (mask & 2) != 0;
                let n2 = (mask & 4) != 0;
                if mask > 0 {
                    sql_duckdb::append_row(t, 1, 1, n0);
                    sql_duckdb::append_row(t, 1, 3, n1);
                    sql_duckdb::append_row(t, 2, 5, n2);
                }
                var cnt: i64 = 0;
                var acc: i64 = 0;
                if mask > 0 && !n0 && 1 >= min_v {
                    if op == 0 { acc += 1; } else if op == 1 { acc = cnt + 1; } else if op == 2 { acc = if cnt == 0 || 1 < acc { 1 } else { acc }; } else { acc = if cnt == 0 || 1 > acc { 1 } else { acc }; }
                    cnt += 1;
                }
                if mask > 0 && !n1 && 3 >= min_v {
                    if op == 0 { acc += 3; } else if op == 1 { acc = cnt + 1; } else if op == 2 { acc = if cnt == 0 || 3 < acc { 3 } else { acc }; } else { acc = if cnt == 0 || 3 > acc { 3 } else { acc }; }
                    cnt += 1;
                }
                let exp = op >= 0 && op <= 3 && mask > 0 && cnt > 0;
                let res = sql_duckdb::execute_query(t, op, 1, min_v);
                let post = if exp { res.matched == cnt && res.value == acc && res.rc == 0 } else { res.rc > 0 && res.matched == 0 };
                law(idx, exp, res.ok, post);
                idx += 1;
            }
        }
    }
}
