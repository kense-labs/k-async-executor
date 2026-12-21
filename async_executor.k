namespace async_executor;
import std;
import .internal.async_executor_core;

struct Executor {
    head:         i64     = 0,
    tail:         i64     = 0,
    ready:        i64     = 0,
    completed:    i64     = 0,
    last_task_id: i64     = -1,
    queue:        i64[32] = [0; 32],
}

inline fn executor_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid budget or task id"; }
    return "ready queue full";
}

inline fn spawn_ready(ex: Executor&, task_id: i64) -> i64 {
    if task_id <= 0 { return 1; }
    if ex.ready >= 32 { return 2; }
    ex.queue[(ex.tail) & 31] = task_id;
    ex.tail = async_executor_core::ring_next(ex.tail);
    ex.ready += 1;
    return 0;
}

inline fn run_ready(ex: Executor&, budget: i64, ran: i64&) -> i64 {
    ran = 0;
    if budget < 1 { return 1; }
    let todo = async_executor_core::min_i64(ex.ready, budget);
    if todo > 0 {
        ex.last_task_id = ex.queue[(ex.head + todo - 1) & 31];
        ex.head = (ex.head + todo) & 31;
        ex.ready -= todo;
        ex.completed += todo;
        ran = todo;
    }
    return 0;
}

inline fn run_until_idle(ex: Executor&) -> i64 {
    let todo = ex.ready;
    if todo > 0 {
        ex.last_task_id = ex.queue[(ex.head + todo - 1) & 31];
        ex.head = (ex.head + todo) & 31;
        ex.ready = 0;
        ex.completed += todo;
    }
    return todo;
}

inline fn ready_count(ex: Executor&) -> i64 { return ex.ready; }
inline fn completed_count(ex: Executor&) -> i64 { return ex.completed; }
inline fn is_idle(ex: Executor&) -> bool { return ex.ready == 0; }

inline fn reset(ex: Executor&) {
    ex.head = 0;
    ex.tail = 0;
    ex.ready = 0;
    ex.completed = 0;
    ex.last_task_id = -1;
}
