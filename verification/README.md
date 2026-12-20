# 有限域契约验证

- 实现提交 `afb6b866aa977b48b4f2545a09ea9d84b76fb65c`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为RocksDB 原子 WriteBatch 引擎，预校验整批 Put/Delete 键合法性与容量上限，失败批次绝不部分可见。
- [独立判据及枚举](model.k) 生成 54 个观察值，期望为真的有 20 个，为假的有 34 个。
- 输入边界为批次大小 0..4、合法/非法键组合与已有键状态共 48 组原子提交。
- 契约文件 SHA-256 为 `a785b2a5f43132b0ba5bc05b7aa35cbe7e1daa43ad70b019ba5ccb9d545e5b3a`。

## 结果

```text
states: 107 generated, 54 distinct, 0 left on queue, depth 2
actions (times enabled): Done=53 Evaluate=53
VERDICT: PASS
states: 109 generated, 55 distinct, 0 left on queue, depth 2
actions (times enabled): Done=54 Evaluate=54
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `        if !kv_rocksdb_core::valid_op(ops[i], keys[i]) {` 改为 `        if kv_rocksdb_core::valid_op(ops[i], keys[i]) {` 后，第 18 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
