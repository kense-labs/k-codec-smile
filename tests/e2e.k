import std;
import codec_smile from "..";

fn main() {
    var tok = codec_smile::SmileToken { .. };
    // Header + Tiny ASCII len 3 (0x42) "abc"
    let good: u8[8] = [0x3a, 0x29, 0x0a, 0x00, 0x42, 97, 98, 99];
    assert(codec_smile::has_smile_header(good));
    assert(codec_smile::read_token(good, tok) == 0 && tok.kind == 4 && tok.text[..] == "abc" && tok.consumed == 8);

    // Truncated Tiny ASCII rejected
    let trunc: u8[7] = [0x3a, 0x29, 0x0a, 0x00, 0x42, 97, 98];
    let rc_t = codec_smile::read_token(trunc, tok);
    assert(rc_t == 2 && codec_smile::smile_diagnostic(rc_t) == "truncated_token");

    // Bad header rejected
    let bad_h: u8[5] = [0x00, 0x29, 0x0a, 0x00, 0x23];
    assert(codec_smile::read_token(bad_h, tok) == 1);

    // Header-only truncation, scalar/container tokens, unsupported token & diagnostic
    let hdr_only: u8[4] = [0x3a, 0x29, 0x0a, 0x00];
    assert(codec_smile::read_token(hdr_only, tok) == 2);
    let t_null: u8[5] = [0x3a, 0x29, 0x0a, 0x00, 0x21];
    assert(codec_smile::read_token(t_null, tok) == 0 && tok.kind == 1);
    let t_false: u8[5] = [0x3a, 0x29, 0x0a, 0x00, 0x22];
    assert(codec_smile::read_token(t_false, tok) == 0 && tok.kind == 2);
    let t_true: u8[5] = [0x3a, 0x29, 0x0a, 0x00, 0x23];
    assert(codec_smile::read_token(t_true, tok) == 0 && tok.kind == 3);
    let t_sobj: u8[5] = [0x3a, 0x29, 0x0a, 0x00, 0xfa];
    assert(codec_smile::read_token(t_sobj, tok) == 0 && tok.kind == 5);
    let t_eobj: u8[5] = [0x3a, 0x29, 0x0a, 0x00, 0xfb];
    assert(codec_smile::read_token(t_eobj, tok) == 0 && tok.kind == 6);
    let t_unk: u8[5] = [0x3a, 0x29, 0x0a, 0x00, 0x99];
    assert(codec_smile::read_token(t_unk, tok) == 3);
    assert(codec_smile::smile_diagnostic(3) == "unsupported_token");

    // New APIs: write_smile_header, write_scalar_token, write_tiny_ascii, read_token_at
    var stream: u8[>..] = [];
    assert(codec_smile::write_smile_header(0, stream));
    assert(codec_smile::write_scalar_token(5, stream));
    assert(codec_smile::write_tiny_ascii("ok", stream));
    assert(codec_smile::write_scalar_token(6, stream));
    var next_off: i64 = 0;
    assert(codec_smile::read_token_at(stream[..], 4, tok, next_off) == 0 && tok.kind == 5 && next_off == 5);
    assert(codec_smile::read_token_at(stream[..], next_off, tok, next_off) == 0 && tok.kind == 4 && tok.text[..] == "ok" && next_off == 8);
    assert(codec_smile::read_token_at(stream[..], next_off, tok, next_off) == 0 && tok.kind == 6 && next_off == 9);
    print("E2E OK");
}
