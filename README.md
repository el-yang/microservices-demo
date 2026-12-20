<!-- <p align="center">
<img src="/src/frontend/static/icons/Hipster_HeroLogoMaroon.svg" width="300" alt="Online Boutique" />
</p> -->
![持续集成](https://github.com/GoogleCloudPlatform/microservices-demo/workflows/Continuous%20Integration%20-%20Main/Release/badge.svg)

> **给中文学习者的入口：** 本仓库的文档、界面文案与源码注释已整体翻译为中文。建议先阅读 [`docs/zh-CN/学习计划.html`](docs/zh-CN/学习计划.html)（交互式学习计划，可直接在浏览器打开），按阶段循序渐进地学习。

**Online Boutique（在线精品店）** 是一个“云优先”的微服务演示应用。它是一个基于 Web 的电子商务应用，用户可以浏览商品、将商品加入购物车并完成购买。

Google 使用这个应用来演示开发者如何借助 Google Cloud 产品实现企业级应用的现代化改造，涉及的产品包括：[Google Kubernetes Engine（GKE）](https://cloud.google.com/kubernetes-engine)、[Cloud Service Mesh（CSM）](https://cloud.google.com/service-mesh)、[gRPC](https://grpc.io/)、[Cloud Operations](https://cloud.google.com/products/operations)、[Spanner](https://cloud.google.com/spanner)、[Memorystore](https://cloud.google.com/memorystore)、[AlloyDB](https://cloud.google.com/alloydb) 以及 [Gemini](https://ai.google.dev/)。该应用可以运行在任意 Kubernetes 集群上。

如果你正在使用这个演示项目，请给本仓库点个 **★Star** 以示支持！

**致 Google 员工：** 请填写 [go/microservices-demo](http://go/microservices-demo) 处的表单。

## 架构

**Online Boutique** 由 11 个微服务组成，这些微服务用不同的编程语言编写，彼此之间通过 gRPC 通信。

[![微服务架构图](/docs/img/architecture-diagram.png)](/docs/img/architecture-diagram.png)

**Protocol Buffers（协议缓冲区）定义**位于 [`./protos` 目录](/protos)。

| 服务                                                 | 语言          | 说明                                                                                     |
| ---------------------------------------------------- | ------------- | ---------------------------------------------------------------------------------------- |
| [frontend（前端）](/src/frontend)                   | Go            | 对外暴露 HTTP 服务器以提供网站页面。无需注册/登录，会自动为所有用户生成会话 ID。         |
| [cartservice（购物车服务）](/src/cartservice)       | C#            | 将用户购物车中的商品保存到 Redis 并从中读取。                                            |
| [productcatalogservice（商品目录服务）](/src/productcatalogservice) | Go            | 从 JSON 文件提供商品列表，支持搜索商品和获取单个商品。                                   |
| [currencyservice（货币服务）](/src/currencyservice) | Node.js       | 将一种货币金额转换为另一种货币。使用从欧洲中央银行获取的真实汇率，是 QPS 最高的服务。   |
| [paymentservice（支付服务）](/src/paymentservice)   | Node.js       | 按给定金额对给定的信用卡信息进行扣款（模拟），并返回交易 ID。                            |
| [shippingservice（配送服务）](/src/shippingservice) | Go            | 根据购物车估算运费，并将商品配送到指定地址（模拟）。                                     |
| [emailservice（邮件服务）](/src/emailservice)       | Python        | 向用户发送订单确认邮件（模拟）。                                                         |
| [checkoutservice（结算服务）](/src/checkoutservice) | Go            | 获取用户购物车、生成订单，并编排支付、配送与邮件通知流程。                               |
| [recommendationservice（推荐服务）](/src/recommendationservice) | Python        | 根据购物车中的商品推荐其他商品。                                                         |
| [adservice（广告服务）](/src/adservice)             | Java          | 根据给定的上下文关键词提供文字广告。                                                     |
| [loadgenerator（压测生成器）](/src/loadgenerator)   | Python/Locust | 持续发送请求，模拟真实的用户购物流程来访问前端。                                         |

## 界面截图

| 首页                                                                                                         | 结算页面                                                                                                    |
| ----------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------ |
| [![商店首页截图](/docs/img/online-boutique-frontend-1.png)](/docs/img/online-boutique-frontend-1.png) | [![结算页面截图](/docs/img/online-boutique-frontend-2.png)](/docs/img/online-boutique-frontend-2.png) |

## 快速开始（GKE）

1. 确认你已满足以下前置条件：
   - 拥有一个 [Google Cloud 项目](https://cloud.google.com/resource-manager/docs/creating-managing-projects#creating_a_project)。
   - Shell 环境中已安装 `gcloud`、`git` 和 `kubectl`。

2. 克隆最新的主版本。

   ```sh
   git clone --depth 1 --branch v0 https://github.com/GoogleCloudPlatform/microservices-demo.git
   cd microservices-demo/
   ```

   参数 `--depth 1` 表示不下载完整的 git 提交历史。

3. 设置 Google Cloud 项目与区域，并确保已启用 Google Kubernetes Engine API。

   ```sh
   export PROJECT_ID=<PROJECT_ID>
   export REGION=us-central1
   gcloud services enable container.googleapis.com \
     --project=${PROJECT_ID}
   ```

   请将 `<PROJECT_ID>` 替换为你的 Google Cloud 项目 ID。

4. 创建一个 GKE 集群并获取它的访问凭据。

   ```sh
   gcloud container clusters create-auto online-boutique \
     --project=${PROJECT_ID} --region=${REGION} \
     --labels dev-tutorial=online-boutique
   ```

   创建集群可能需要几分钟时间。

5. 将 Online Boutique 部署到集群中。

   ```sh
   kubectl apply -f ./release/kubernetes-manifests.yaml
   ```

6. 等待 Pod 进入就绪状态。

   ```sh
   kubectl get pods
   ```

   几分钟后，你应该能看到各 Pod 处于 `Running` 状态：

   ```
   NAME                                     READY   STATUS    RESTARTS   AGE
   adservice-76bdd69666-ckc5j               1/1     Running   0          2m58s
   cartservice-66d497c6b7-dp5jr             1/1     Running   0          2m59s
   checkoutservice-666c784bd6-4jd22         1/1     Running   0          3m1s
   currencyservice-5d5d496984-4jmd7         1/1     Running   0          2m59s
   emailservice-667457d9d6-75jcq            1/1     Running   0          3m2s
   frontend-6b8d69b9fb-wjqdg                1/1     Running   0          3m1s
   loadgenerator-665b5cd444-gwqdq           1/1     Running   0          3m
   paymentservice-68596d6dd6-bf6bv          1/1     Running   0          3m
   productcatalogservice-557d474574-888kr   1/1     Running   0          3m
   recommendationservice-69c56b74d4-7z8r5   1/1     Running   0          3m1s
   redis-cart-5f59546cdd-5jnqf              1/1     Running   0          2m58s
   shippingservice-6ccc89f8fd-v686r         1/1     Running   0          2m58s
   ```

7. 使用 frontend 的外部 IP，在浏览器中访问 Web 前端。

   ```sh
   kubectl get service frontend-external | awk '{print $4}'
   ```

   在浏览器中访问 `http://EXTERNAL_IP`，即可打开你的 Online Boutique 实例。

8. 恭喜！你已经部署了默认版本的 Online Boutique。若要部署 Online Boutique 的其他变体（例如集成 Google Cloud Operations 链路追踪、Istio 等），请参阅[使用 Kustomize 部署 Online Boutique 的各种变体](#deploy-online-boutique-variations-with-kustomize)。

9. 使用完毕后，删除 GKE 集群。

   ```sh
   gcloud container clusters delete online-boutique \
     --project=${PROJECT_ID} --region=${REGION}
   ```

   删除集群可能需要几分钟时间。

## 其他部署方式

- **Terraform**：[参阅这些说明](/terraform)，了解如何使用 [Terraform](https://www.terraform.io/intro) 部署 Online Boutique。
- **Istio / Cloud Service Mesh**：[参阅这些说明](/kustomize/components/service-mesh-istio/README.md)，了解如何在基于 Istio 的服务网格中部署 Online Boutique。
- **非 GKE 集群（Minikube、Kind 等）**：参阅[开发指南](/docs/development-guide.md)，了解如何在非 GKE 集群上部署 Online Boutique。
- **基于 Gemini 的 AI 助手**：[参阅这些说明](/kustomize/components/shopping-assistant/README.md)，了解如何部署一个由 Gemini 驱动、可根据图片推荐商品的 AI 助手。
- **更多变体**：[`/kustomize` 目录](/kustomize) 中包含了使用其他变体定制 Online Boutique 部署的说明。

## 文档

- [开发指南](/docs/development-guide.md)：了解如何在本地运行和开发这个应用。
- [学习计划（中文）](/docs/zh-CN/学习计划.html)：面向零基础学习者的分阶段路线图。

## 以 Online Boutique 为主题的演示

- [使用 Docker Hardened Images（DHI）对 OnlineBoutique 示例应用进行安全加固](https://medium.com/google-cloud/security-hardening-of-the-onlineboutique-sample-apps-with-docker-hardened-images-dhi-ca1fad348343)
- [Alpine、distroless 还是 scratch？](https://medium.com/google-cloud/alpine-distroless-or-scratch-caac35250e0b)
- [平台工程实战：使用 Score 和 Humanitec 部署 Online Boutique 示例应用](https://medium.com/p/d99101001e69)
- [结合 Istio 与 Anthos Service Mesh（ASM）使用全新的 Kubernetes Gateway API](https://medium.com/p/9d64c7009cd)
- [在 AKS 上为 Online Boutique 示例使用 Azure Redis 缓存](https://medium.com/p/981bd98b53f8)
- [Sail Sharp：优化并加固 Kubernetes 上 .NET 容器的 8 个技巧](https://medium.com/p/c68ba253844a)
- [使用 Anthos 和 Google Cloud Spanner 部署多区域应用](https://medium.com/google-cloud/a2ea3493ed0)
- [在 GKE 上为 Online Boutique 示例使用 Google Cloud Memorystore（Redis）](https://medium.com/p/82f7879a900d)
- [使用 Helm 简化 Online Boutique 的部署，并集成服务网格、GitOps 等](https://medium.com/p/246119e46d53)
- [如何借助 Apigee 和 Anthos Service Mesh 降低微服务复杂度](https://cloud.google.com/blog/products/application-modernization/api-management-and-service-mesh-go-together)
- [Kubernetes 1.24+ 中的 gRPC 健康探针](https://medium.com/p/b5bd26253a4c)
- [为 Online Boutique 示例使用 Google Cloud Spanner](https://medium.com/p/f7248e077339)
- [无缝加密服务网格中任意应用到 Memorystore（Redis）的流量](https://medium.com/google-cloud/64b71969318d)
- [借助 Cloud Service Mesh 和 Anthos Config Management 加强应用安全](https://cloud.google.com/service-mesh/docs/strengthen-app-security)
- [从边缘到网格：通过 GKE Ingress 暴露服务网格应用](https://cloud.google.com/architecture/exposing-service-mesh-apps-through-gke-ingress)
- [借助 Cloud Operations Sandbox 迈出走向 SRE 的第一步](https://cloud.google.com/blog/products/operations/on-the-road-to-sre-with-cloud-operations-sandbox)
- [在 Cloud Service Mesh 上部署 Online Boutique 示例应用](https://cloud.google.com/service-mesh/docs/onlineboutique-install-kpt)
- [Anthos Service Mesh 工作坊：实验指南](https://codelabs.developers.google.com/codelabs/anthos-service-mesh-workshop)
- [KubeCon EU 2019 —— 重塑网络：深入剖析 Istio 的多集群网关（Steve Dake）](https://youtu.be/-t2BfT59zJA?t=982)
- Google Cloud Next'18 旧金山站
  - [第一天主题演讲](https://youtu.be/vJ9OaAqfxo4?t=2416)：展示 GKE On-Prem
  - [第三天主题演讲](https://youtu.be/JQPOPV_VH5w?t=815)：展示 Stackdriver APM（链路追踪、代码搜索、性能剖析、Google Cloud Build）
  - [Istio 服务管理入门](https://www.youtube.com/watch?v=wCJrdKdD6UM&feature=youtu.be&t=586)
- [Google Cloud Next'18 伦敦站主题演讲](https://youtu.be/nIq2pkNcfEI?t=3071)：展示 Stackdriver 事件响应管理
- [展示 Go Micro 的微服务演示](https://github.com/go-micro/demo)
