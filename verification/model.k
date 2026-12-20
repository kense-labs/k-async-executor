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
}
