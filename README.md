# k-sql-duckdb

K0609 · 列式分析引擎 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

列式分析引擎，支持按组过滤与 SUM/COUNT/MIN/MAX 聚合，跳过 NULL 行并在非法操作码或空表时返回诊断。

## 架构与安装

根门面 [`sql_duckdb.k`](sql_duckdb.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import sql_duckdb;`：

```sh
k add kense-labs/k-sql-duckdb --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](sql_duckdb.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：操作码 0..4、过滤阈值 0..2 与 2x2x2 行有效/NULL 组合共 120 组状态，对照独立标量参考聚合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
