import std;
import async_executor from "..";

fn main() {
    var ex = async_executor::Executor { .. };
    var ran: i64 = 0;
    // 01: spawn 3 tasks, run with budget 2, then drain remaining 1
    assert(async_executor::spawn_ready(ex, 101) == 0);
    assert(async_executor::spawn_ready(ex, 102) == 0);
    assert(async_executor::spawn_ready(ex, 103) == 0);
    assert(async_executor::run_ready(ex, 2, ran) == 0 && ran == 2 && ex.ready == 1 && ex.last_task_id == 102);
    assert(async_executor::run_ready(ex, 4, ran) == 0 && ran == 1 && ex.ready == 0 && ex.completed == 3 && ex.last_task_id == 103);

    // 02: zero budget rejected
    let rc_b = async_executor::run_ready(ex, 0, ran);
    assert(rc_b == 1 && async_executor::executor_diagnostic(rc_b) == "invalid budget or task id");

    // 03: idle executor runs 0 tasks cleanly
    assert(async_executor::run_ready(ex, 2, ran) == 0 && ran == 0);

    // 04: ready queue full diagnostic
    var ex2 = async_executor::Executor { .. };
    for i in 32 {
        assert(async_executor::spawn_ready(ex2, i + 1) == 0);
    }
    let rc_full = async_executor::spawn_ready(ex2, 99);
    assert(rc_full == 2 && async_executor::executor_diagnostic(rc_full) == "ready queue full");
    assert(async_executor::executor_diagnostic(0) == "ok");

    // 05: run_until_idle, ready_count, completed_count, is_idle, reset
    assert(async_executor::ready_count(ex2) == 32 && !async_executor::is_idle(ex2));
    assert(async_executor::run_until_idle(ex2) == 32 && async_executor::is_idle(ex2) && async_executor::completed_count(ex2) == 32 && ex2.last_task_id == 32);
    async_executor::reset(ex2);
    assert(async_executor::is_idle(ex2) && async_executor::completed_count(ex2) == 0 && ex2.last_task_id == -1);
    print("E2E OK");
}
