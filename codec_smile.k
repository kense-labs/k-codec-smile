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

inline fn has_smile_header(buf: const u8[:]) -> bool {
    return codec_smile_core::check_smile_hdr(buf);
}

inline fn read_token_at(buf: const u8[:], offset: i64, out: SmileToken&, next_off: i64&) -> i64 {
    out = SmileToken { .. };
    next_off = offset;
    if offset < 0 || offset >= buf.len {
        return 2;
    }
    let tok = buf[offset];
    if tok == 0x21 {
        out = SmileToken { kind: 1, consumed: 1, .. };
        next_off = offset + 1;
        return 0;
    }
    if tok == 0x22 {
        out = SmileToken { kind: 2, consumed: 1, .. };
        next_off = offset + 1;
        return 0;
    }
    if tok == 0x23 {
        out = SmileToken { kind: 3, consumed: 1, .. };
        next_off = offset + 1;
        return 0;
    }
    if tok == 0xfa {
        out = SmileToken { kind: 5, consumed: 1, .. };
        next_off = offset + 1;
        return 0;
    }
    if tok == 0xfb {
        out = SmileToken { kind: 6, consumed: 1, .. };
        next_off = offset + 1;
        return 0;
    }
    if tok >= 0x40 && tok <= 0x5f {
        let slen = (tok as i64 - 0x40) + 1;
        let pos = offset + 1;
        if slen > 31 || pos + slen > buf.len {
            return 2;
        }
        out = SmileToken { kind: 4, text: buf[pos..pos + slen], consumed: 1 + slen };
        next_off = pos + slen;
        return 0;
    }
    return 3;
}

inline fn read_token(buf: const u8[:], out: SmileToken&) -> i64 {
    out = SmileToken { .. };
    if !codec_smile_core::check_smile_hdr(buf) {
        return 1;
    }
    var next_off: i64 = 0;
    let rc = read_token_at(buf, 4, out, next_off);
    if rc == 0 {
        out.consumed = next_off;
    }
    return rc;
}

inline fn write_smile_header(flags: u8, out: u8[>..]&) -> bool {
    out.push(0x3a);
    out.push(0x29);
    out.push(0x0a);
    out.push(flags & 0x0f);
    return true;
}

inline fn write_scalar_token(kind: i64, out: u8[>..]&) -> bool {
    if kind == 1 { out.push(0x21); return true; }
    if kind == 2 { out.push(0x22); return true; }
    if kind == 3 { out.push(0x23); return true; }
    if kind == 5 { out.push(0xfa); return true; }
    if kind == 6 { out.push(0xfb); return true; }
    return false;
}

inline fn write_tiny_ascii(s: const u8[:], out: u8[>..]&) -> bool {
    if s.len < 1 || s.len > 31 {
        return false;
    }
    out.push((0x40 + s.len - 1) as u8);
    for i in s.len {
        out.push(s[i]);
    }
    return true;
}
