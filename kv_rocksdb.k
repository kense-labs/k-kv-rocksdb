namespace kv_rocksdb;

import std;
import .internal.kv_rocksdb_core;

struct MemTable {
    seq:     i64      = 0,
    present: bool[16] = [false; 16],
    vals:    i64[16]  = [0; 16],
}

struct BatchStatus {
    ok:      bool = false,
    rc:      i64  = 0,
    seq:     i64  = 0,
    applied: i64  = 0,
}

fn rocksdb_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "empty or oversized write batch"; }
    return "invalid batch entry rejected atomically";
}

fn write_batch(mt: MemTable&, ops: const i64[:], keys: const i64[:], vals: const i64[:], count: i64) -> BatchStatus {
    if count <= 0 || count > 8 || count > ops.len || count > keys.len || count > vals.len {
        return BatchStatus { ok: false, rc: 1, seq: mt.seq, applied: 0 };
    }
    for i in 0..count {
        if !kv_rocksdb_core::valid_op(ops[i], keys[i]) {
            return BatchStatus { ok: false, rc: 2, seq: mt.seq, applied: 0 };
        }
    }
    for i in 0..count {
        let k = keys[i];
        if ops[i] == 1 {
            mt.present[(k) & 15] = true;
            mt.vals[(k) & 15] = vals[(i) & 15];
        } else {
            mt.present[(k) & 15] = false;
            mt.vals[(k) & 15] = 0;
        }
        mt.seq += 1;
    }
    return BatchStatus { ok: true, rc: 0, seq: mt.seq, applied: count };
}
