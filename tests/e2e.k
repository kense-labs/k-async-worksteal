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
    print("E2E OK");
}
