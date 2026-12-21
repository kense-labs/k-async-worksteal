import std;
import async_worksteal from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    for pre in 0..5 {
        for base in 0..4 {
            var dq = async_worksteal::WorkDeque { top: base, bottom: base, .. };
            for i in pre { let _ = async_worksteal::push_local(dq, 100 + i); }
            let want = pre > 0;
            var got: i64 = -1;
            let rc = async_worksteal::steal_work(dq, got);
            var ok = true;
            if want {
                if rc != 0 || got != 100 || (dq.bottom - dq.top) != pre - 1 { ok = false; }
            } else {
                if rc == 0 || got != 0 || dq.top != dq.bottom { ok = false; }
            }
            law(k, want, rc == 0, ok);
            k += 1;
        }
    }
    var src = async_worksteal::WorkDeque { .. };
    var dst = async_worksteal::WorkDeque { .. };
    for i in 0..4 { let _ = async_worksteal::push_local(src, 10 + i); }
    let moved = async_worksteal::steal_batch(src, dst, 2);
    let ex_ok = moved == 2 && async_worksteal::deque_len(src) == 2 && async_worksteal::deque_len(dst) == 2
        && !async_worksteal::is_empty(dst) && !async_worksteal::is_full(dst);
    async_worksteal::reset(src);
    law(k, true, ex_ok, ex_ok && async_worksteal::is_empty(src));
}
