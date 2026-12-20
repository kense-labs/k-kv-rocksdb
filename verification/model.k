import std;
import kv_rocksdb from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for cnt in 0..3 {
        for op0 in 1..3 {
            for k0 in 0..3 {
                for k1 in 0..3 {
                    var mt = kv_rocksdb::MemTable { .. };
                    mt.present[1] = true;
                    mt.vals[1] = 5;
                    mt.seq = 1;
                    let ops:  i64[2] = [op0, 1];
                    let keys: i64[2] = [k0, k1];
                    let vals: i64[2] = [40, 50];
                    var exp = cnt > 0;
                    if cnt >= 1 && (k0 <= 0 || k0 > 15) { exp = false; }
                    if cnt >= 2 && (k1 <= 0 || k1 > 15) { exp = false; }
                    let r = kv_rocksdb::write_batch(mt, ops[..], keys[..], vals[..], cnt);
                    let post = if exp {
                        r.rc == 0 && r.applied == cnt && mt.seq == 1 + cnt
                    } else {
                        r.rc > 0 && mt.seq == 1 && mt.present[1] && mt.vals[1] == 5
                    };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
