# T4 · MLA RoPE 与压缩 KV Cache 写入融合

`fused_mla_rope_cache_write` 融合 MLA 的 RoPE 计算与压缩 KV Cache 分页写入。

- [算子补丁](ntops.patch)包含 `ntops@6de173f` 的 kernel、Torch 封装和测试，以及 `ntops@d322c2f` 的对应 benchmark。
- [源码准备说明](../../README.md#准备源码) · [原始技术报告](../../shared/technical_report.md)
