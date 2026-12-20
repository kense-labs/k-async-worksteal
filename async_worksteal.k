namespace async_worksteal;
import std;
import .internal.core;

struct WorkDeque {
    top:    i64     = 0,
    bottom: i64     = 0,
    tasks:  i64[16] = [0; 16],
}

fn worksteal_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "work deque full"; }
    return "work deque empty";
}

fn push_local(dq: WorkDeque&, task_id: i64) -> i64 {
    if dq.bottom - dq.top >= 16 { return 1; }
    dq.tasks[core::slot_of(dq.bottom)] = task_id;
    dq.bottom += 1;
    return 0;
}

fn pop_local(dq: WorkDeque&, task_id: i64&) -> i64 {
    task_id = 0;
    if dq.bottom <= dq.top { return 2; }
    dq.bottom -= 1;
    task_id = dq.tasks[core::slot_of(dq.bottom)];
    return 0;
}

fn steal_work(dq: WorkDeque&, task_id: i64&) -> i64 {
    task_id = 0;
    if dq.top >= dq.bottom {
        return 2;
    }
    task_id = dq.tasks[core::slot_of(dq.top)];
    dq.top += 1;
    return 0;
}
