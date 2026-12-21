namespace iot_offline;

import std;
import .internal.iot_offline_core;

struct OfflineQueue {
    last_acked_seq:  i64 = 0,
    total_accounted: i64 = 0,
}

struct FlushReport {
    ok:                bool = false,
    rc:                i64  = 0,
    accepted_count:    i64  = 0,
    duplicate_skipped: i64  = 0,
    new_acked_seq:     i64  = 0,
}

inline fn offline_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "empty_event_batch"; }
    return "invalid_event_sequence";
}

inline fn flush_events(q: OfflineQueue&, seqs: const i64[:], vals: const i64[:], n: i64) -> FlushReport {
    if n <= 0 || n > 16 || n > seqs.len || n > vals.len {
        return FlushReport { ok: false, rc: 1, .. };
    }
    for i in 0..n {
        if seqs[i] <= 0 { return FlushReport { ok: false, rc: 2, .. }; }
    }
    var acc:  i64 = 0;
    var dups: i64 = 0;
    var high = q.last_acked_seq;
    for i in 0..n {
        let seq = seqs[i];
        if seq > q.last_acked_seq {
            q.total_accounted += vals[i];
            acc += 1;
            high = iot_offline_core::max_i64(high, seq);
            q.last_acked_seq = high;
        } else {
            dups += 1;
        }
    }
    return FlushReport { ok: true, rc: 0, accepted_count: acc, duplicate_skipped: dups, new_acked_seq: q.last_acked_seq };
}
