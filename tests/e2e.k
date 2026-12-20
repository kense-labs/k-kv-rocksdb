import std;
import kv_rocksdb from "..";

fn main() {
    var mt = kv_rocksdb::MemTable { .. };
    let ops:  i64[2] = [1, 1];
    let keys: i64[2] = [1, 2];
    let vals: i64[2] = [10, 20];
    let r1 = kv_rocksdb::write_batch(mt, ops[..], keys[..], vals[..], 2);
    assert(r1.ok && r1.seq == 2 && mt.present[1] && mt.vals[2] == 20);

    let bad_ops:  i64[2] = [2, 1];
    let bad_keys: i64[2] = [1, 99];
    let r2 = kv_rocksdb::write_batch(mt, bad_ops[..], bad_keys[..], vals[..], 2);
    assert(!r2.ok && r2.rc == 2 && mt.present[1] && mt.vals[1] == 10 && mt.seq == 2);
    assert(kv_rocksdb::rocksdb_diagnostic(r2.rc) == "invalid batch entry rejected atomically");

    var mt2 = kv_rocksdb::MemTable { .. };
    let r3 = kv_rocksdb::write_batch(mt2, ops[..], keys[..], vals[..], 1);
    assert(r3.ok && mt2.seq == 1 && mt.seq == 2);
    // edge coverage
    let e_cnt = kv_rocksdb::write_batch(mt, ops[..], keys[..], vals[..], 0);
    assert(!e_cnt.ok && e_cnt.rc == 1 && kv_rocksdb::rocksdb_diagnostic(e_cnt.rc) == "empty or oversized write batch");
    let del_ops:  i64[1] = [2];
    let del_keys: i64[1] = [1];
    let del_vals: i64[1] = [0];
    let r_del = kv_rocksdb::write_batch(mt, del_ops[..], del_keys[..], del_vals[..], 1);
    assert(r_del.ok && !mt.present[1] && mt.vals[1] == 0);
    print("E2E OK");
}
