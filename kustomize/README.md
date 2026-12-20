# 使用 Kustomize 部署 Online Boutique

本页介绍如何使用 [Kustomize](https://kustomize.io/) 部署 [Online Boutique](https://github.com/GoogleCloudPlatform/microservices-demo) 示例应用的各种变体。每一种变体都被设计为一个 [**Kustomize 组件（component）**](https://github.com/kubernetes-sigs/kustomize/blob/master/examples/components.md)，因此可以在一次部署中组合多个变体。

## 什么是 Kustomize？

Kustomize 是一个 Kubernetes 配置管理工具，允许用户在不重复复制清单的前提下定制清单配置。它的功能已内置到 `kubectl` 中，可通过 `kubectl apply -k` 使用。更多关于 Kustomize 的信息请参阅 [Kustomize 官网](https://kustomize.io/)。

## 前置条件

可选地，你可以[安装 `kustomize` 二进制文件](https://kubectl.docs.kubernetes.io/installation/)以避免手动编辑 `kustomization.yaml` 文件。Online Boutique 的说明中经常使用 `kustomize edit`（例如 `kustomize edit add component components/some-component`），但你可以跳过这些命令，改为手动把组件加入 [`/kustomize/kustomization.yaml` 文件](/kustomize/kustomization.yaml)。

你需要一个用于部署 Online Boutique Kubernetes 清单的 Kubernetes 集群。若要搭建 GKE（Google Kubernetes Engine）集群，可以按照[根目录 `/README.md`](/README.md) 中的说明操作。

## 使用 Kustomize 部署 Online Boutique

1. 从本仓库根目录进入 `kustomize/` 目录。

    ```bash
    cd kustomize/
    ```

1. 查看由 `kustomize/kustomization.yaml` 定义的默认 Kustomize 配置将会生成什么内容（此时尚未真正部署）。

    ```bash
    kubectl kustomize .
    ```

1. 应用默认的 Kustomize 配置（`kustomize/kustomization.yaml`）。

    ```bash
    kubectl apply -k .
    ```

1. 等待所有 Pod 的 `STATUS` 显示为 `Running`。

    ```bash
    kubectl get pods
    ```

    输出应与下面类似：

    ```terminal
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
    shippingservice-6ccc89f8fd-v686r         1/1     Running   0          2m58s
    ```

    _注意：部署变更生效可能需要 2–3 分钟。_

1. 使用 frontend 的 `EXTERNAL_IP` 在浏览器中访问 Web 前端。

    ```bash
    kubectl get service frontend-external | awk '{print $4}'
    ```

    注意：GCP 配置负载均衡器期间，你可能看到 `<pending>`。如果出现这种情况，请等待几分钟后重新运行该命令。

## 使用 Kustomize 部署 Online Boutique 的各种变体

以下是可用的 Kustomize 组件变体列表：

- [**切换为 Cymbal Shops 品牌**](components/cymbal-branding)
  - 将所有与 Online Boutique 相关的品牌更改为 Google Cloud 的虚构公司 —— Cymbal Shops。代码会在 `frontend` 服务中新增/启用环境变量 `CYMBAL_BRANDING`。
- [**集成 Google Cloud Operations**](components/google-cloud-operations)
  - 为 Online Boutique 中的多个服务启用 Monitoring（Stats，监控指标）、Tracing（链路追踪）与 Profiler（性能剖析）。代码会为每个 YAML 配置文件添加相应的环境变量（`ENABLE_STATS`、`ENABLE_TRACING`、`DISABLE_PROFILER`）。
- [**集成 Memorystore（Redis）**](components/memorystore)
  - Online Boutique 的默认部署使用集群内的 `redis` 数据库存储购物车内容。Memorystore 变体会用其自有的 Memorystore（Redis）数据库覆盖默认数据库。这些改动直接影响 `cartservice`。
- [**集成 Spanner**](components/spanner)
  - Online Boutique 的默认部署使用集群内的 `redis` 数据库存储购物车内容。Spanner 变体会用其自有的 Spanner 数据库覆盖默认数据库。这些改动直接影响 `cartservice`。
- [**集成 AlloyDB**](components/alloydb)
  - Online Boutique 的默认部署使用集群内的 `redis` 数据库存储购物车内容。AlloyDB 变体会用其自有的 AlloyDB 数据库覆盖默认数据库。这些改动直接影响 `cartservice`。
- [**使用网络策略加固**](components/network-policies)
  - 为 Online Boutique 部署细粒度的 `NetworkPolicy`。
- [**更新容器镜像的仓库名称**](components/container-images-registry)
- [**更新容器镜像的标签（tag）**](components/container-images-tag)
- [**为容器镜像添加标签后缀**](components/container-images-tag-suffix)
- [**不公开暴露 `frontend`**](components/non-public-frontend)
- [**让 `frontend` 只管理一个共享会话**](components/single-shared-session)
- [**配置 `Istio` 服务网格资源**](components/service-mesh-istio)

### 选择变体

要使用这些变体定制 Online Boutique，需要更新默认的 `kustomize/kustomization.yaml` 文件。你可以手动编辑、使用 `sed`，或像下面演示的那样使用 `kustomize edit` 命令。

#### 使用 `kustomize edit` 选择变体

下面以 [**Cymbal Shops 品牌**](components/cymbal-branding) 变体为例，在 `kustomize/` 目录下运行以下命令：

```bash
kustomize edit add component components/cymbal-branding
```

之后还可以继续组合其他变体，例如 [**Google Cloud Operations**](components/google-cloud-operations)：

```bash
kustomize edit add component components/google-cloud-operations
```

### 部署所选的变体

如前所述，你可以通过运行 `kubectl kustomize .` 在本地渲染这些清单，也可以通过运行 `kubectl apply -k .` 进行部署。

例如，对应的 `kustomization.yaml` 可能如下所示：

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- base
components:
- components/cymbal-branding
- components/google-cloud-operations
```

### 使用远程 Kustomize 目标

Kustomize 支持引用公开的远程资源，因此 `kustomization.yaml` 也可以写成：

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- github.com/GoogleCloudPlatform/microservices-demo/kustomize/base
components:
- github.com/GoogleCloudPlatform/microservices-demo/kustomize/components/cymbal-branding
- github.com/GoogleCloudPlatform/microservices-demo/kustomize/components/google-cloud-operations
```

进一步了解 [Kustomize 远程目标](https://github.com/kubernetes-sigs/kustomize/blob/master/examples/remoteBuild.md)。
