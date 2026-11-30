# T3 · Gated RMSNorm

`rms_norm_gated` 在同一 kernel 中完成 RMS 归一化、权重缩放和门控。

- [算子补丁](ntops.patch)包含 `ntops@3544f0d` 的 kernel、Torch 封装和测试，以及 `ntops@d322c2f` 的对应 benchmark。
- [源码准备说明](../../README.md#准备源码) · [原始技术报告](../../shared/technical_report.md)
