import std;
import iot_offline from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let s0s: const i64[4] = [0, 4, 5, 6];
    let s1s: const i64[4] = [0, 5, 6, 8];
    for i in 0..4 {
        for j in 0..4 {
            var q = iot_offline::OfflineQueue { last_acked_seq: 5, total_accounted: 10 };
            let seqs: const i64[2] = [s0s[i], s1s[j]];
            let vals: const i64[2] = [3, 7];
            let exp = s0s[i] > 0 && s1s[j] > 0;
            let r = iot_offline::flush_events(q, seqs[..], vals[..], 2);
            var wtot: i64 = 10;
            var cur:  i64 = 5;
            if exp {
                if s0s[i] > cur { wtot += 3; cur = s0s[i]; }
                if s1s[j] > cur { wtot += 7; cur = s1s[j]; }
            }
            let post = if exp {
                r.rc == 0 && q.total_accounted == wtot && q.last_acked_seq == cur && (r.accepted_count + r.duplicate_skipped == 2)
            } else {
                r.rc == 2 && q.total_accounted == 10
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
