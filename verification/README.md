# 有限域契约验证

- 实现提交 `0bf688a85ccb20d3c80d6031619f1da4a330dfe4`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为列式分析引擎，支持按组过滤与 SUM/COUNT/MIN/MAX 聚合，跳过 NULL 行并在非法操作码或空表时返回诊断。
- [独立判据及枚举](model.k) 生成 120 个观察值，期望为真的有 52 个，为假的有 68 个。
- 输入边界为操作码 0..4、过滤阈值 0..2 与 2x2x2 行有效/NULL 组合共 120 组状态，对照独立标量参考聚合。
- 契约文件 SHA-256 为 `630b3bcc2a007c60bd950bbdfb2d2b72d9a242510578132fdb84e038e03876b7`。

## 结果

```text
states: 239 generated, 120 distinct, 0 left on queue, depth 2
actions (times enabled): Done=119 Evaluate=119
VERDICT: PASS
states: 241 generated, 121 distinct, 0 left on queue, depth 2
actions (times enabled): Done=120 Evaluate=120
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if op < 0 || op > 3 || tbl.len <= 0 {` 改为 `    if op < 0 || op >= 3 || tbl.len <= 0 {` 后，第 73 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
