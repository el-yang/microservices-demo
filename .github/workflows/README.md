# GitHub Actions 工作流

本页介绍 Online Boutique 应用的 CI/CD 工作流，它们在 [GitHub Actions](https://github.com/GoogleCloudPlatform/microservices-demo/actions) 中运行。

## 基础设施

Online Boutique 的 CI/CD 流水线运行在 GitHub 托管的标准 runner（Ubuntu）上。

我们还托管了一个测试用 GKE 集群，部署测试就在该集群上运行。每个 PR 在集群中都有自己独立的命名空间。

## 工作流

**注意**：为了让当前的 CI/CD 配置在你的拉取请求上生效，你必须直接从本仓库拉出分支（不要使用 fork）。这是因为 fork 时不会复制这些测试所需的 GitHub secrets。

### 代码测试 - [ci-pr.yaml](ci-pr.yaml)

这些测试会在每个未关闭 PR 的每次提交、以及向 main 分支或任何发布分支的每次提交时运行。目前，该工作流只运行 Go 单元测试。


### 部署测试 - [ci-pr.yaml](ci-pr.yaml)

这些测试会在每个未关闭 PR 的每次提交、以及向 main 分支或任何发布分支的每次提交时运行。该工作流会：

1. 如果 PR 对应的 GKE 命名空间尚不存在，就在 PR 专用 GKE 集群中为该 PR 创建一个独立命名空间。
2. 使用 `skaffold run` 构建并推送该 PR 提交专属的镜像，然后 skaffold 通过 `kubernetes-manifests` 将这些镜像部署到测试集群中该 PR 的命名空间。
3. 测试并确认所有 Pod 都能启动并进入就绪状态。
4. 获取 frontend 服务的 LoadBalancer IP。
5. 将该 IP 以评论形式发到拉取请求中，用于预发布验证。

### 推送并部署最新版本 - [push-deploy](push-deploy.yml)

这是持续部署工作流，会在每次向 main 分支提交时运行。该工作流会：

1. 为每个服务构建容器镜像，并打上 `latest` 标签。
2. 将这些镜像推送到 Google Container Registry。

注意，该工作流不会更新 `release/kubernetes-manifests.yaml` 中使用的镜像标签 —— 这些发布清单绑定的是稳定的 `v0.x.x` 发布版本。

### 清理 - [cleanup.yaml](cleanup.yaml)

该工作流按小时定时运行（也可以通过 `workflow_dispatch` 手动触发），用于在测试集群中删除那些已关闭或已合并的拉取请求所对应的 PR 专用 GKE 命名空间（`pr<N>`）。

### 手动发布构建器 - [make-release.yaml](make-release.yaml)

该工作流通过 `workflow_dispatch` 事件手动触发，用于自动化发布流程。运行时它会：
1. 校验发布版本号的格式。
2. 自动完成容器镜像的构建并推送到 Google Cloud Build。
3. 自动重新生成 Kubernetes 清单和 Kustomize 基础配置。
4. 打包并推送 Helm Chart。
5. 为仓库创建分支并打标签。
6. 自动发起一个目标分支为 `main` 的新 Pull Request，并附上发布检查清单。
