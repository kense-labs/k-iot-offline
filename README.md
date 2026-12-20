# k-iot-offline

K1872 · 离线遥测队列 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

断网离线遥测事件队列补发刷新器，按 last_acked_seq 自动去重跳过已确认重放事件并累加新增事件入账，绝不重复入账。

## 架构与安装

根门面 [`iot_offline.k`](iot_offline.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import iot_offline;`：

```sh
k add kense-labs/k-iot-offline --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](iot_offline.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：已确认序号与重放/新事件组合共 16 组离线队列补发验证。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
