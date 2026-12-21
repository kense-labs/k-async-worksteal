namespace async_worksteal;
import std;
import .internal.async_worksteal_core;

struct WorkDeque {
    top:    i64     = 0,
    bottom: i64     = 0,
    tasks:  i64[16] = [0; 16],
}

inline fn worksteal_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "work deque full"; }
    return "work deque empty";
}

inline fn push_local(dq: WorkDeque&, task_id: i64) -> i64 {
    if dq.bottom - dq.top >= 16 { return 1; }
    dq.tasks[async_worksteal_core::slot_of(dq.bottom)] = task_id;
    dq.bottom += 1;
    return 0;
}

inline fn pop_local(dq: WorkDeque&, task_id: i64&) -> i64 {
    task_id = 0;
    if dq.bottom <= dq.top { return 2; }
    dq.bottom -= 1;
    task_id = dq.tasks[async_worksteal_core::slot_of(dq.bottom)];
    return 0;
}

inline fn steal_work(dq: WorkDeque&, task_id: i64&) -> i64 {
    task_id = 0;
    if dq.top >= dq.bottom {
        return 2;
    }
    task_id = dq.tasks[async_worksteal_core::slot_of(dq.top)];
    dq.top += 1;
    return 0;
}

inline fn deque_len(dq: WorkDeque&) -> i64 { return dq.bottom - dq.top; }
inline fn is_empty(dq: WorkDeque&) -> bool { return dq.bottom <= dq.top; }
inline fn is_full(dq: WorkDeque&) -> bool { return dq.bottom - dq.top >= 16; }

inline fn steal_batch(src: WorkDeque&, dst: WorkDeque&, max_items: i64) -> i64 {
    if max_items <= 0 { return 0; }
    let avail = src.bottom - src.top;
    let space = 16 - (dst.bottom - dst.top);
    var n = if avail < max_items { avail } else { max_items };
    if space < n { n = space; }
    if n <= 0 { return 0; }
    for i in n {
        dst.tasks[async_worksteal_core::slot_of(dst.bottom)] = src.tasks[async_worksteal_core::slot_of(src.top)];
        src.top += 1;
        dst.bottom += 1;
    }
    return n;
}

inline fn reset(dq: WorkDeque&) {
    dq.top = 0;
    dq.bottom = 0;
}
