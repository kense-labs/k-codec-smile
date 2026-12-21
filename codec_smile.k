namespace codec_smile;

import std;
import .internal.codec_smile_core;

// token_kind: 1=NULL 2=FALSE 3=TRUE 4=TINY_ASCII 5=START_OBJ 6=END_OBJ
struct SmileToken {
    kind:     i64      = 0,
    text:     u8[..31] = "",
    consumed: i64      = 0,
}

inline fn smile_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_smile_header"; }
    if rc == 2 { return "truncated_token"; }
    return "unsupported_token";
}

inline fn read_token(buf: const u8[:], out: SmileToken&) -> i64 {
    out = SmileToken { .. };
    if !codec_smile_core::check_smile_hdr(buf) {
        return 1;
    }
    if buf.len < 5 {
        return 2;
    }
    let tok = buf[4];
    if tok == 0x21 {
        out = SmileToken { kind: 1, consumed: 5, .. };
        return 0;
    }
    if tok == 0x22 {
        out = SmileToken { kind: 2, consumed: 5, .. };
        return 0;
    }
    if tok == 0x23 {
        out = SmileToken { kind: 3, consumed: 5, .. };
        return 0;
    }
    if tok == 0xfa {
        out = SmileToken { kind: 5, consumed: 5, .. };
        return 0;
    }
    if tok == 0xfb {
        out = SmileToken { kind: 6, consumed: 5, .. };
        return 0;
    }
    if tok >= 0x40 && tok <= 0x5f {
        let slen = (tok as i64 - 0x40) + 1;
        let pos: i64 = 5;
        if pos + slen > buf.len {
            return 2;
        }
        out = SmileToken { kind: 4, text: buf[pos..pos + slen], consumed: pos + slen };
        return 0;
    }
    return 3;
}
