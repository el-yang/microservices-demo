# 发布 Online Boutique

本文档完整介绍了为 Online Boutique 创建新版本的发布流程。

## 打发布标签的前置条件

1. 使用[语义化版本号](https://semver.org/)（`vX.Y.Z`），选择下一个合理的[发布标签](https://github.com/GoogleCloudPlatform/microservices-demo/releases)。

   如果本次发布包含重要的功能变更，请更新次版本号（`Y`）；否则，对于缺陷修复版本或标准的季度发布，请更新修订号（`Z`）。

2. 确保以下命令位于你的 `PATH` 中：
   - `gsed`（在 macOS 上来自 `gnu-sed` Brew 包，或在 Linux 上将 `sed` 建立软链接）
   - `gcloud`
   - `helm`

3. 确保你的 `gcloud` 已完成身份认证：

   ```sh
   gcloud auth login
   gcloud auth configure-docker us-central1-docker.pkg.dev
   ```

## 创建发布分支与 PR

开始新发布的首选方式是在 GitHub Actions 中运行 **Manual Release Builder（手动发布构建器）** 工作流。

### 触发发布工作流

1. 在 GitHub 上打开仓库的 **Actions** 标签页。
2. 在左侧边栏中选择 **Manual Release Builder** 工作流。
3. 点击 **Run workflow（运行工作流）** 下拉按钮。
4. 填写参数：
   - **发布版本号（例如 v0.3.5）**：填写版本字符串 `vX.Y.Z`。
   - **容器镜像的仓库前缀**：默认为 `us-central1-docker.pkg.dev/online-boutique-ci/microservices-demo`。
   - **发布 CI 使用的 Google Cloud 项目 ID**：默认为 `online-boutique-ci`。
5. 点击 **Run workflow（运行工作流）**。

该工作流会执行以下操作：
1. 构建并推送所有服务的容器镜像。
2. 重新生成 YAML 清单和 Kustomize 基础配置。
3. 打包并推送 Helm Chart。
4. 创建并推送新分支 `release/vX.Y.Z`（PR 合并后，git 标签 `vX.Y.Z` 会在 `main` 上自动创建）。
5. 自动发起一个以 `main` 为目标分支的 Pull Request，其中包含发布检查清单。

### 备选方案：手动发布脚本

如果你需要在本地机器上手动执行发布流程，请先确保已安装并认证好上述前置工具，然后运行 `make-release.sh` 脚本：

```sh
# 假设你当前位于 microservices-demo 仓库的根目录
export TAG=vX.Y.Z # 这是新版本号（例如 `v0.3.5`）
export REPO_PREFIX=us-central1-docker.pkg.dev/online-boutique-ci/microservices-demo # 这是存放带标签镜像的 Docker 仓库
export PROJECT_ID=online-boutique-ci # 这是发布 CI 使用的 Google Cloud 项目
./docs/releasing/make-release.sh
```

脚本执行完成后，你可以在 GitHub 的分支列表中手动创建一个指向 `main` 的 Pull Request。

该流程会触发多项 CI 检查，并把发布版本部署到临时集群进行预演。PR 通过审核且所有检查全部通过后，即可合并该分支。请务必在 PR 描述中包含发布草稿（见下一节），方便审核人查看。

审核完成、准备合并时，请注意不要在该过程中删除发布分支。

## 为发布添加说明

PR 完全合并后，`Tag Release on Merge` 工作流会自动在 `main` 的合并提交上打上 `vX.Y.Z` 标签。之后你就可以为该[标签](https://github.com/GoogleCloudPlatform/microservices-demo/tags)创建新的发布版本（如果工作流尚未完成，也可以直接在 GitHub Releases 界面创建指向 `main` 的标签）：
- 在 [tags](https://github.com/GoogleCloudPlatform/microservices-demo/tags) 页面中，点击最新标签所在行的面包屑导航
- 选择 `Create release`（创建发布）选项

发布说明中应简要描述自上一个版本以来的变更（例如修复的缺陷和新功能）。你可以参考已有的[发布列表](https://github.com/GoogleCloudPlatform/microservices-demo/releases)来获取灵感。

> ***注意：*** 无需手动上传任何附件，它们会自动从所打标签对应的修订版本中获取

## 部署到生产环境

发布说明发布后，你应该将生产环境的版本替换为新发布的版本。

1. 连接到 [online-boutique-release GKE 集群](https://pantheon.corp.google.com/kubernetes/clusters/details/us-central1-c/online-boutique-release/details?project=online-boutique-ci)：

   ```sh
   gcloud container clusters get-credentials online-boutique-release \
     --zone us-central1-c --project online-boutique-ci
   ```

2. 将 `release/kubernetes-manifests.yaml` 部署到该集群：

   ```sh
   kubectl apply -f ./release/kubernetes-manifests.yaml
   ```

3. 删除不需要的对象：

   ```sh
   kubectl delete service frontend-external
   kubectl delete deployment loadgenerator
   ```

3. 确认 [cymbal-shops.retail.cymbal.dev](https://cymbal-shops.retail.cymbal.dev) 可以正常访问。

## 更新主版本标签

1. 更新对应的主版本标签（例如 `v1`）：

  ```sh
  export MAJOR_TAG=v0 # 按需修改（改为 v1/v2/v3 等）
  git checkout main
  git pull origin main
  git push --delete origin ${MAJOR_TAG} # 删除远程标签（如果存在）
  git tag --delete ${MAJOR_TAG} # 删除本地标签（如果存在）
  git tag -a ${MAJOR_TAG} -m "Updating ${MAJOR_TAG} to its most recent release: ${TAG}"
  git push origin ${MAJOR_TAG} # 将新标签推送到 origin
  ```

## 在内部公告新版本

新版本发布后，你可以通过 [g/online-boutique-announce](https://groups.google.com/a/google.com/g/online-boutique-announce) 发布公告。
