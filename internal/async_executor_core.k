namespace async_executor_core;
import std;

inline fn min_i64(a: i64, b: i64) -> i64 {
    return if a < b { a } else { b };
}

inline fn ring_next(i: i64) -> i64 {
    let n = i + 1;
    return if n >= 32 { 0 } else { n };
}
