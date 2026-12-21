import std;
import async_executor from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    for n in 0..5 {
        for bud in -1..5 {
            var ex = async_executor::Executor { .. };
            for i in n { let _ = async_executor::spawn_ready(ex, i + 1); }
            let want = bud >= 1;
            var ran: i64 = -1;
            let rc = async_executor::run_ready(ex, bud, ran);
            var ok = true;
            if want {
                let exp = if n < bud { n } else { bud };
                if rc != 0 || ran != exp || ex.ready != n - exp || ex.completed != exp { ok = false; }
            } else {
                if rc == 0 || ran != 0 || ex.ready != n || ex.completed != 0 { ok = false; }
            }
            law(k, want, rc == 0, ok);
            k += 1;
        }
    }
    var ex2 = async_executor::Executor { .. };
    let _ = async_executor::spawn_ready(ex2, 11);
    let _ = async_executor::spawn_ready(ex2, 22);
    let ex_ok = async_executor::ready_count(ex2) == 2 && !async_executor::is_idle(ex2)
        && async_executor::run_until_idle(ex2) == 2 && async_executor::is_idle(ex2)
        && async_executor::completed_count(ex2) == 2 && ex2.last_task_id == 22;
    async_executor::reset(ex2);
    law(k, true, ex_ok, ex_ok && async_executor::is_idle(ex2) && async_executor::completed_count(ex2) == 0);
}
