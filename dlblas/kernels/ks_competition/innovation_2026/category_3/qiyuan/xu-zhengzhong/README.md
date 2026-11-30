# KernelSwift 算子创新大赛 启元赛道 T1–T4

| 赛题 | 算子 | ntops 实现提交 |
| --- | --- | --- |
| [T1](tasks/T1/README.md) | MXFP4 W4A16 分组专家矩阵乘 `mxfp4_w4a16_grouped_mm` | `2f7b26d` |
| [T2](tasks/T2/README.md) | Block-Scaled FP8 矩阵乘 `block_scaled_fp8_mm` | `6ec3332` |
| [T3](tasks/T3/README.md) | Gated RMSNorm `rms_norm_gated` | `3544f0d` |
| [T4](tasks/T4/README.md) | MLA RoPE 与压缩 KV Cache 写入融合 `fused_mla_rope_cache_write` | `6de173f` |

四题的 benchmark、技术报告及构建评测入口来自 `ntops@d322c2f`。原始构建说明声明的依赖为发布包 `ninetoothed>=0.16.0`。

## 准备源码

需要 Bash、Git、`awk` 和 GitHub 访问权限。从本目录运行以下命令。工作目录的父目录须已存在，工作目录本身由脚本创建。

```bash
# 准备 T2 及其依赖 T1
bash scripts/prepare.sh T2 /path/to/workspace/t2-source

# 还原完整交付
bash scripts/prepare.sh all /path/to/workspace/all-source
```

单题模式包含对应的算子、测试源码和 benchmark。T2 的 Torch 封装从 T1 模块导入量化配置枚举，因此 T2 模式同时还原 T1。`all` 还原 `ntops@d322c2f` 的完整源码树，包含 `scripts/build_and_evaluate.sh`。准备脚本只执行 Git 源码还原和树哈希校验，基线和各模式的预期树记录在 [sources.lock](sources.lock)。

原始实验结果、设备要求和评测命令见[技术报告](shared/technical_report.md)和[构建与评测说明](shared/build_and_evaluate.md)。本次收录仅做了源码还原校验。
