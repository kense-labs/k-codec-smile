import std;
import codec_smile from "..";

fn main() {
    var tok = codec_smile::SmileToken { .. };
    // Header + Tiny ASCII len 3 (0x42) "abc"
    let good: u8[8] = [0x3a, 0x29, 0x0a, 0x00, 0x42, 97, 98, 99];
    assert(codec_smile::read_token(good, tok) == 0 && tok.kind == 4 && tok.text[..] == "abc" && tok.consumed == 8);

    // Truncated Tiny ASCII rejected
    let trunc: u8[7] = [0x3a, 0x29, 0x0a, 0x00, 0x42, 97, 98];
    let rc_t = codec_smile::read_token(trunc, tok);
    assert(rc_t == 2 && codec_smile::smile_diagnostic(rc_t) == "truncated_token");

    // Bad header rejected
    let bad_h: u8[5] = [0x00, 0x29, 0x0a, 0x00, 0x23];
    assert(codec_smile::read_token(bad_h, tok) == 1);
    print("E2E OK");
}
