# k-doc-css

K0246 · 选择器匹配 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

对单根 XML 风格文档匹配区分大小写的标签、通配符、类、ID、属性存在与引号等值、子代、后代及分组，按文档顺序去重，返回先序编号及原文字节范围。错误 6 的位置对应选择器。未覆盖 HTML 容错、CSS 转义、伪类、兄弟组合及命名空间。

## 使用与验证

在消费项目运行 `k add kense-labs/k-doc-css` 和 `k lock`，然后在源码中使用 `import doc_css;`。

[实现](doc_css.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

四种祖先间距、六档深度、两种组合关系和四种类名，逐项核对节点编号、字节范围及超限偏移。另测转义属性、分组去重、空文档、错配与重复属性、非法语法及独立重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
