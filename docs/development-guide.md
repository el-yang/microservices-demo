# 开发指南

本文档说明如何借助命令行工具 `skaffold` 在本地构建并运行 Online Boutique 的源代码。

## 前置条件

- [Docker for Desktop](https://www.docker.com/products/docker-desktop)
- [kubectl](https://kubernetes.io/docs/tasks/tools/)（对于方案 1 - GKE，可通过 `gcloud components install kubectl` 安装）
- [skaffold **2.0.2+**](https://skaffold.dev/docs/install/)（推荐使用最新版本），这是一个用于批量构建和部署 Docker 镜像的工具。
- 克隆本仓库。
    ```sh
    git clone https://github.com/GoogleCloudPlatform/microservices-demo
    cd microservices-demo/
    ```
- 一个已启用 Google Container Registry 的 Google Cloud 项目（用于方案 1 - GKE）。
- [Minikube](https://minikube.sigs.k8s.io/docs/start/)（可选，用于方案 2 - 本地集群）
- [Kind](https://kind.sigs.k8s.io/)（可选，用于方案 2 - 本地集群）

## 方案 1：Google Kubernetes Engine（GKE）

> 💡 如果你使用 Google Cloud，并希望在一个更贴近真实环境的集群上尝试，推荐采用此方案。**注意**：如果你的集群启用了 Workload Identity，
> [请参阅这些说明](https://cloud.google.com/kubernetes-engine/docs/how-to/workload-identity#enable)

1.  创建一个 Google Kubernetes Engine 集群，并确保 `kubectl` 指向该集群。

    ```sh
    gcloud services enable container.googleapis.com
    ```

    ```sh
    gcloud container clusters create-auto online-boutique --region=us-central1 --labels dev-tutorial=online-boutique
    ```

    ```
    kubectl get nodes
    ```

2.  在你的 GCP 项目中启用 Artifact Registry（AR），并配置 `docker` CLI 向 AR 进行身份认证：

    ```sh
    gcloud services enable artifactregistry.googleapis.com
    ```

    ```sh
    gcloud artifacts repositories create microservices-demo \
      --repository-format=docker \
      --location=us \
    ```

    ```sh
    gcloud auth configure-docker -q 
    ```

3.  在仓库根目录下运行：

    ```
    skaffold run --default-repo=us-docker.pkg.dev/PROJECT_ID/microservices-demo
    ```
    
    其中 `PROJECT_ID` 需要替换为你的 Google Cloud 项目 ID。

    该命令会依次执行以下操作：

    - 构建容器镜像。
    - 将镜像推送到 AR。
    - 应用 `./kubernetes-manifests` 中的清单，把应用部署到 Kubernetes。

    **故障排查：** 如果在 Google Cloud Shell 上遇到 “No space left on device”（磁盘空间不足）错误，可以改用 Google Cloud Build 构建镜像：[启用 Cloud Build API](https://console.cloud.google.com/flows/enableapi?apiid=cloudbuild.googleapis.com)，
    然后运行 `skaffold run -p gcb --default-repo=us-docker.pkg.dev/[PROJECT_ID]/microservices-demo`。

4.  获取应用的外部 IP 地址，然后在浏览器中访问应用以确认部署成功。

        kubectl get service frontend-external

5.  访问 `http://EXTERNAL-IP` 打开 Web 前端。

## 方案 2：本地集群

1. 使用下列任一工具启动本地 Kubernetes 集群：

    - 启动 **Minikube**（已在 Ubuntu Linux 上测试）。请确保本地 Kubernetes 集群至少具备：
        - 4 个 CPU
        - 4.0 GiB 内存
        - 32 GB 磁盘空间

      ```shell
      minikube start --cpus=4 --memory 4096 --disk-size 32g
      ```

    - 启动 **Docker for Desktop**（已在 Mac/Windows 上测试）。进入 Preferences（偏好设置）：
        - 勾选 “Enable Kubernetes”，
        - 将 CPU 设置为至少 3 个，内存至少 6.0 GiB
        - 在 “Disk” 标签页中，将磁盘空间设置为至少 32 GB

    - 启动一个 **Kind** 集群：

      ```shell
      kind create cluster
      ```

2. 运行 `kubectl get nodes`，确认你已连接到对应的控制平面。

3. 运行 `skaffold run`（首次运行会比较慢，大约需要 20 分钟）。
   该命令会构建并部署应用。如果你需要在重构代码后自动重新构建镜像，请运行 `skaffold dev` 命令。

4. 运行 `kubectl get pods`，确认各 Pod 已就绪并处于运行状态。

5. 运行 `kubectl port-forward deployment/frontend 8080:8080`，将本地端口转发到 frontend 服务。

6. 访问 `localhost:8080` 打开 Web 前端。

## 新增一个微服务

总体而言，Online Boutique 的核心微服务集合已经相当完整，未来不太会变动；但有时新增一个可选的附加微服务来补充核心服务会很有用。

关于如何新增微服务的步骤说明，请参阅[新增微服务](adding-new-microservice.md)指南。

## 清理

如果你使用 `skaffold run` 命令部署了应用，可以运行 `skaffold delete` 清理已部署的资源。
