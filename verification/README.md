# 有限域契约验证

- 实现提交 `ff05074493d391490116f2687bd6e1e9b2cb33cc`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为Smile 二进制 JSON 令牌流解码器，校验 ":)\n" (0x3A 0x29 0x0A) 魔数与版本号、Tiny ASCII 字符串 (0x40..0x5F) 及起止对象标记。
- [独立判据及枚举](model.k) 生成 33 个观察值，期望为真的有 8 个，为假的有 25 个。
- 输入边界为覆盖魔数合法性、版本高 4 位、Tiny ASCII/布尔/空值令牌与截断字符串共 32 组样本。
- 契约文件 SHA-256 为 `38108bd28e44a31e8d255974cdbd4747b8c446fa985a25dcccda6c665ff0cb29`。

## 结果

```text
states: 65 generated, 33 distinct, 0 left on queue, depth 2
actions (times enabled): Done=32 Evaluate=32
VERDICT: PASS
states: 67 generated, 34 distinct, 0 left on queue, depth 2
actions (times enabled): Done=33 Evaluate=33
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if !codec_smile_core::check_smile_hdr(buf) {` 改为 `if !codec_smile_core::check_smile_hdr(buf) && false {` 后，第 0 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
