# 有限域契约验证

- 实现提交 `da548e74593ebc6d14de353d411996ffec45b414`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为对单根 XML 风格文档匹配区分大小写的标签、通配符、类、ID、属性存在与引号等值、子代、后代及分组，按文档顺序去重，返回先序编号及原文字节范围。错误 6 的位置对应选择器。未覆盖 HTML 容错、CSS 转义、伪类、兄弟组合及命名空间。
- [独立判据及枚举](model.k) 生成 192 个观察值，期望为真的有 80 个，为假的有 112 个。
- 输入边界为四种祖先间距、六档深度、两种组合关系和四种类名，逐项核对节点编号、字节范围及超限偏移。另测转义属性、分组去重、空文档、错配与重复属性、非法语法及独立重放。
- 契约文件 SHA-256 为 `3e9cd9be745fcf2fbd57ea1a60a86d7497e311230e4b65331de45f8259912bdc`。

## 结果

```text
states: 383 generated, 192 distinct, 0 left on queue, depth 2
actions (times enabled): Done=191 Evaluate=191
VERDICT: PASS
states: 385 generated, 193 distinct, 0 left on queue, depth 2
actions (times enabled): Done=192 Evaluate=192
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if direct { break; }` 改为 `if !direct { break; }` 后，第 72 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
