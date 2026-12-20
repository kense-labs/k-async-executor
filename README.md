# k-async-executor

K0159 · 自定义执行器 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

带时间片预算的自定义 FIFO 任务执行器，每轮最多执行 budget 个就绪任务并精确累计完成数，拒绝非正预算。

## 架构与安装

根门面 [`async_executor.k`](async_executor.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import async_executor;`：

```sh
k add kense-labs/k-async-executor --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](async_executor.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：就绪任务数 0..5 与执行预算 -1..4 的全组合，核对预算校验、执行数等于 min(ready, budget) 与剩余队列守恒。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
