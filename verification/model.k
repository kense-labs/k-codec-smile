import std;
import codec_smile from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for hdr_ok in 2 {
        for tok_mode in 4 {
            for extra in 0..4 {
                var buf: u8[>..] = [];
                buf.push(0x3a);
                buf.push(0x29);
                buf.push(0x0a);
                buf.push(if hdr_ok == 1 { 0x00 } else { 0xf0 });
                // 0: TRUE (0x23), 1: Tiny ASCII len=2 (0x41), 2: Tiny ASCII len=3 (0x42), 3: unsupported (0xee)
                if tok_mode == 0 {
                    buf.push(0x23);
                } else if tok_mode == 1 {
                    buf.push(0x41);
                } else if tok_mode == 2 {
                    buf.push(0x42);
                } else {
                    buf.push(0xee);
                }
                for j in extra { buf.push(65); }
                let expected = hdr_ok == 1
                    && (tok_mode == 0 || (tok_mode == 1 && extra >= 2) || (tok_mode == 2 && extra >= 3));
                var tok = codec_smile::SmileToken { .. };
                let rc = codec_smile::read_token(buf[..], tok);
                let actual = rc == 0;
                let post = if expected { tok.consumed >= 5 && tok.kind > 0 } else { tok.consumed == 0 && rc != 0 };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
    var stream: u8[>..] = [];
    let w0 = codec_smile::write_smile_header(0, stream);
    let w1 = codec_smile::write_scalar_token(5, stream);
    let w2 = codec_smile::write_tiny_ascii("ok", stream);
    let w3 = codec_smile::write_scalar_token(6, stream);
    var t1 = codec_smile::SmileToken { .. };
    var t2 = codec_smile::SmileToken { .. };
    var t3 = codec_smile::SmileToken { .. };
    var next_off: i64 = 0;
    let r1 = codec_smile::read_token_at(stream[..], 4, t1, next_off);
    let r2 = codec_smile::read_token_at(stream[..], next_off, t2, next_off);
    let r3 = codec_smile::read_token_at(stream[..], next_off, t3, next_off);
    law(idx, true, w0 && w1 && w2 && w3 && r1 == 0 && r2 == 0 && r3 == 0 && codec_smile::has_smile_header(stream[..]), t1.kind == 5 && t2.text[..] == "ok" && t3.kind == 6 && next_off == 9);
}
