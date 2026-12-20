## 产品需求

本文档列出了对本仓库所做的每一项修改都必须满足的需求。
每一项修改都必须：

1. 保留 Kubernetes 初学者所走的“黄金用户旅程”。
1. 保留演示的简洁性。
1. 保留 GKE 快速开始的简洁性。

这些需求针对的是 Online Boutique 的默认部署（默认配置）。
任何违反上述规则的修改都不应进入 Online Boutique 的默认配置。
此类修改只能以“可选启用（opt-in）”的方式提供——理想情况下，如果它们符合 [Online Boutique 的宗旨](/docs/purpose.md)，应当以 [Kustomize 组件](https://github.com/GoogleCloudPlatform/microservices-demo/tree/main/kustomize/components) 的形式提供。

### 1. 保留 Kubernetes 初学者所走的“黄金用户旅程”

关于 Online Boutique 的以下说法必须始终成立：

> Google 之外的任何人，都能在一个 [_kind_ Kubernetes 集群](https://kind.sigs.k8s.io/)上部署 Online Boutique 的默认配置。

这一说法描述了我们期望新接触 Kubernetes 的用户在入门 Online Boutique 时所经历的“黄金用户旅程”。

能够在 _kind_ 集群上运行 Online Boutique，意味着 Online Boutique 是免费且与云厂商无关的。这与 [Google 的使命](https://about.google/)——让信息普遍可获取并发挥价值——是一致的。具体来说，Online Boutique 应当对刚接触 Kubernetes 的开发者同样有用且易于使用。

### 2. 保留演示的简洁性

新的改动不应让现场演示和教程中展示的主要用户流程变得复杂。

目前，主要用户流程如下：
1. 在浏览器中访问 Online Boutique。
2. 从首页选择一件商品并加入购物车。
3. 结算表单已预先填入占位数据（例如收货地址）。
4. 用户结算并完成订单。

### 3. 保留 GKE 快速开始的简洁性

新的改动不应给 [Online Boutique 主快速开始文档](https://github.com/GoogleCloudPlatform/microservices-demo#quickstart-gke) 增加额外的复杂度。

特别是，新的改动不应在该快速开始流程中增加额外的必需步骤或额外的必需工具。

理想情况下，对 Online Boutique 默认功能的扩展（例如新增一个微服务或集成一项新的云服务）应当以 [Kustomize 组件](https://github.com/GoogleCloudPlatform/microservices-demo/tree/main/kustomize/components) 的形式添加，由用户自行选择是否启用。
