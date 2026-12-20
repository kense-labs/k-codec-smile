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
}
