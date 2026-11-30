# T2 · Block-Scaled FP8 矩阵乘

`block_scaled_fp8_mm` 在矩阵乘 kernel 中处理 FP8 分块缩放。Torch 封装从 T1 模块导入 `ScalingType` 和 `SwizzleType`。

- [算子补丁](ntops.patch)包含 `ntops@6ec3332` 的 kernel、Torch 封装和测试，以及 `ntops@d322c2f` 的对应 benchmark。准备脚本先应用 [T1 补丁](../T1/ntops.patch)。
- [源码准备说明](../../README.md#准备源码) · [原始技术报告](../../shared/technical_report.md)
