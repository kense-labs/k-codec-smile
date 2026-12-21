namespace codec_smile_core;

import std;

inline fn check_smile_hdr(buf: const u8[:]) -> bool {
    return buf.len >= 4 && buf[0] == 0x3a && buf[1] == 0x29 && buf[2] == 0x0a && ((buf[3] >> 4) == 0);
}
