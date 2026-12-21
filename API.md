# 二进制令牌流接口草案

建议导入名为 `codec_smile`。以下为讨论用伪签名，未承诺 K ABI。

```text
read_token(buf: const u8[:], out: SmileToken&) -> i64
read_token_at(buf: const u8[:], offset: i64, out: SmileToken&, next_off: i64&) -> i64
has_smile_header(buf: const u8[:]) -> bool
write_smile_header(flags: u8, out: u8[>..]&) -> bool
write_scalar_token(kind: i64, out: u8[>..]&) -> bool
write_tiny_ascii(s: const u8[:], out: u8[>..]&) -> bool
smile_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 模式与二进制片段，首个夹具使用「为二进制令牌流构造最小有效模式与二进制片段，调用 read_token。对照组覆盖空记录、未知字段和多字节整数」 |
| 成功 | 返回类型值与偏移，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。截断输入不得越界读取 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
