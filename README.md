# k-doc-css

K0246 · 选择器匹配 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

对单根 XML 风格文档匹配区分大小写的标签、通配符、类、ID、属性存在与引号等值、子代、后代及分组，按文档顺序去重，返回先序编号及原文字节范围。错误 6 的位置对应选择器。未覆盖 HTML 容错、CSS 转义、伪类、兄弟组合及命名空间。

## 架构与安装

根门面 [`doc_css.k`](doc_css.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import doc_css;`：

```sh
k add kense-labs/k-doc-css --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](doc_css.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：四种祖先间距、六档深度、两种组合关系和四种类名，逐项核对节点编号、字节范围及超限偏移。另测转义属性、分组去重、空文档、错配与重复属性、非法语法及独立重放。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
