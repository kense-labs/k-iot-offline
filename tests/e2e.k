import std;
import iot_offline from "..";

fn main() {
    var q = iot_offline::OfflineQueue { last_acked_seq: 10, total_accounted: 100 };
    // Reconnect replays seq 9, 10 (already acked) and delivers new 11, 12
    let s: const i64[4] = [9, 10, 11, 12];
    let v: const i64[4] = [50, 50, 20, 30];
    let r = iot_offline::flush_events(q, s[..], v[..], 4);
    assert(r.ok && r.accepted_count == 2 && r.duplicate_skipped == 2 && q.total_accounted == 150 && q.last_acked_seq == 12);

    let bad_s: const i64[1] = [0];
    let bad = iot_offline::flush_events(q, bad_s[..], v[..], 1);
    assert(!bad.ok && bad.rc == 2);
    assert(iot_offline::offline_diagnostic(bad.rc) == "invalid_event_sequence");

    let b1 = iot_offline::flush_events(q, s[..], v[..], 0);
    assert(!b1.ok && b1.rc == 1);
    assert(iot_offline::offline_diagnostic(0) == "ok");
    assert(iot_offline::offline_diagnostic(1) == "empty_event_batch");
    print("E2E OK");
}
