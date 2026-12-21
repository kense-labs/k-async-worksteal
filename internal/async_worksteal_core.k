namespace async_worksteal_core;
import std;

inline fn slot_of(pos: i64) -> i64 {
    return pos & 15;
}
