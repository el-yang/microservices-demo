# 将 Online Boutique 与 Google Cloud Operations 集成

默认情况下，Online Boutique 部署的 [Google Cloud Operations](https://cloud.google.com/products/operations) 插桩（instrumentation）是**关闭**的。这包括 Monitoring（Stats，监控指标）、Tracing（链路追踪）和 Profiler（性能剖析）。这意味着即使你在 [GKE](https://cloud.google.com/kubernetes-engine) 上运行本应用，诸如链路追踪（traces）也不会被导出到 [Google Cloud Trace](https://cloud.google.com/trace)。

如果你想重新启用 Google Cloud Operations 插桩，最简单的方式是启用自带的 kustomize 模块：它会开启链路追踪和指标采集，并额外部署一个 [OpenTelemetry Collector](https://opentelemetry.io/docs/collector/)，用于收集 traces 和 metrics 并转发到对应的 Google Cloud 后端。

在本仓库根目录的 `kustomize/` 目录下，执行以下命令：

```bash
kustomize edit add component components/google-cloud-operations
```

这会更新 `kustomize/kustomization.yaml` 文件，更新后的内容类似：

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- base
components:
- components/google-cloud-operations
```

你可以运行 `kubectl kustomize .` 在本地渲染这些清单，也可以通过 `kubectl apply -k .` 进行部署。

你还需要确保 Google Cloud 项目中已启用相关的 Google API：

```bash
PROJECT_ID=<your-gcp-project-id>
gcloud services enable \
    monitoring.googleapis.com \
    cloudtrace.googleapis.com \
    cloudprofiler.googleapis.com \
    --project ${PROJECT_ID}
```

除此之外，还需要为你的 Google 服务账号（GSA）授予以下 IAM 角色：

```bash
PROJECT_ID=<your-gcp-project-id>
GSA_NAME=<your-gsa>

gcloud projects add-iam-policy-binding ${PROJECT_ID} \
  --member "serviceAccount:${GSA_NAME}@${PROJECT_ID}.iam.gserviceaccount.com" \
  --role roles/cloudtrace.agent

gcloud projects add-iam-policy-binding ${PROJECT_ID} \
  --member "serviceAccount:${GSA_NAME}@${PROJECT_ID}.iam.gserviceaccount.com" \
  --role roles/monitoring.metricWriter
  
gcloud projects add-iam-policy-binding ${PROJECT_ID} \
  --member "serviceAccount:${GSA_NAME}@${PROJECT_ID}.iam.gserviceaccount.com" \
  --role roles/cloudprofiler.agent
```

**注意**
目前仅支持链路追踪（trace），对 metrics 等的支持即将推出。

## 变更内容

启用该 kustomize 模块后，大多数服务都会被打上类似下面的配置补丁：

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: productcatalogservice
spec:
  template:
    spec:
      containers:
        - name: server
          env:
          - name: COLLECTOR_SERVICE_ADDR
            value: "opentelemetrycollector:4317"
          - name: ENABLE_STATS
            value: "1"
          - name: ENABLE_TRACING
            value: "1"
```

该补丁设置环境变量以开启 stats 和 tracing 的导出，并告诉服务如何访问新部署的 collector。

## OpenTelemetry Collector

目前，该组件会添加一个 collector 服务，它从各个服务收集 traces 和 metrics，并转发到对应的 Google Cloud 后端。

![Collector 架构图](collector-model.png)

如果你希望尝试不同的后端，可以修改 [otel-collector.yaml](otel-collector.yaml) 中的相关行，将 traces 或 metrics 导出到其他后端。更多细节请参阅 [OpenTelemetry 文档](https://opentelemetry.io/docs/collector/configuration/)。

## Workload Identity

如果你在 GKE 上运行本示例，你的 GKE 集群可能配置了 [Workload Identity](https://cloud.google.com/kubernetes-engine/docs/how-to/workload-identity) 来管理对 Google Cloud API（如 Cloud Trace）的访问。在这种情况下，你可能看不到 traces 被正确导出，或者会在 `opentelemetrycollector` Pod 的日志中看到类似 `failed to export to Google Cloud Trace: rpc error: code = PermissionDenied desc = The caller does not have permission` 的错误信息。要在这种配置下导出 traces，需要将 Kubernetes 的 [ServiceAccount](https://kubernetes.io/docs/tasks/configure-pod-container/configure-service-account/)（`default/default`）与 Google Cloud 上的[默认计算服务账号](https://cloud.google.com/compute/docs/access/service-accounts#default_service_account)（或你为此创建的 GCP 自定义服务账号）关联起来。

* 要获取 Google 服务账号对应的邮箱地址，可在 Cloud Console 的 IAM 部分查看，或在终端运行以下命令：

```bash
gcloud iam service-accounts list
```

* 然后，用下面的命令允许 Kubernetes 服务账号以你的 Google 服务账号身份行事（请使用你自己的 `PROJECT_ID` 和上一步查到的 `GSA_EMAIL`）：

```bash
gcloud iam service-accounts add-iam-policy-binding ${GSA_EMAIL} \
  --role roles/iam.workloadIdentityUser \
  --member "serviceAccount:${PROJECT_ID}.svc.id.goog[default/default]"
```

* 为你的 Kubernetes 服务账号（`default` 命名空间下的 `default/default`）添加注解，指向该 Google IAM 服务账号：

```bash
kubectl annotate serviceaccount default \
  iam.gke.io/gcp-service-account=${GSA_EMAIL}
```

* 最后，重启 `opentelemetrycollector` 部署以使新设置生效：

```bash
kubectl rollout restart deployment opentelemetrycollector
```

新的 Pod 上线后，你应该就能在云控制台中看到 traces 出现了。
