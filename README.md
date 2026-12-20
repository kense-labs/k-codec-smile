# k-codec-smile

K0279 · 二进制令牌流 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

Smile 二进制 JSON 令牌流解码器，校验 ":)\n" (0x3A 0x29 0x0A) 魔数与版本号、Tiny ASCII 字符串 (0x40..0x5F) 及起止对象标记。

## 架构与安装

根门面 [`codec_smile.k`](codec_smile.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import codec_smile;`：

```sh
k add kense-labs/k-codec-smile --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](codec_smile.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖魔数合法性、版本高 4 位、Tiny ASCII/布尔/空值令牌与截断字符串共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
