import std;
import async_worksteal from "..";

fn main() {
    var dq = async_worksteal::WorkDeque { .. };
    var t: i64 = 0;
    // 01: push 10, 20, 30 -> steal takes oldest (10), pop_local takes newest (30)
    assert(async_worksteal::push_local(dq, 10) == 0);
    assert(async_worksteal::push_local(dq, 20) == 0);
    assert(async_worksteal::push_local(dq, 30) == 0);
    assert(async_worksteal::steal_work(dq, t) == 0 && t == 10);
    assert(async_worksteal::pop_local(dq, t) == 0 && t == 30);
    assert(async_worksteal::steal_work(dq, t) == 0 && t == 20);

    // 02: steal from empty returns rc=2
    let rc_e = async_worksteal::steal_work(dq, t);
    assert(rc_e == 2 && t == 0 && async_worksteal::worksteal_diagnostic(rc_e) == "work deque empty");

    // 03: wrap-around reuse preserves FIFO steal
    for i in 1..6 { assert(async_worksteal::push_local(dq, i * 100) == 0); }
    assert(async_worksteal::steal_work(dq, t) == 0 && t == 100);

    // 04: deque_len, is_empty, is_full, steal_batch, reset
    var dst = async_worksteal::WorkDeque { .. };
    assert(async_worksteal::deque_len(dq) == 4 && !async_worksteal::is_empty(dq) && !async_worksteal::is_full(dq));
    assert(async_worksteal::steal_batch(dq, dst, 2) == 2 && async_worksteal::deque_len(dq) == 2 && async_worksteal::deque_len(dst) == 2);
    assert(async_worksteal::steal_work(dst, t) == 0 && t == 200);
    async_worksteal::reset(dq);
    assert(async_worksteal::is_empty(dq) && async_worksteal::deque_len(dq) == 0);
    print("E2E OK");
}
