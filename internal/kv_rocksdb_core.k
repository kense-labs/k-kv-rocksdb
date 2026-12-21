namespace kv_rocksdb_core;

import std;

// op: 1=PUT, 2=DELETE
inline fn valid_op(op: i64, key: i64) -> bool {
    return (op == 1 || op == 2) && key > 0 && key <= 15;
}
