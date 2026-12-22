# 有限域契约验证

- 实现提交 `6ece5b3d72488501a2abf13338033fd0eb39615f`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为带时间片预算的自定义 FIFO 任务执行器，每轮最多执行 budget 个就绪任务并精确累计完成数，拒绝非正预算。
- [独立判据及枚举](model.k) 生成 31 个观察值，期望为真的有 21 个，为假的有 10 个。
- 输入边界为就绪任务数 0..5 与执行预算 -1..4 的全组合，核对预算校验、执行数等于 min(ready, budget) 与剩余队列守恒。
- 契约文件 SHA-256 为 `8a288a36dbd3df33c951576cd6ad97f613e7e754d0a346c1b863811b5a07f82b`。

## 结果

```text
states: 61 generated, 31 distinct, 0 left on queue, depth 2
actions (times enabled): Done=30 Evaluate=30
VERDICT: PASS
states: 63 generated, 32 distinct, 0 left on queue, depth 2
actions (times enabled): Done=31 Evaluate=31
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if budget < 1 { return 1; }` 改为 `if budget < 0 { return 1; }` 后，第 1 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
