# 新增一个微服务

本文档概述了向 Online Boutique 应用新增一个微服务所需的步骤。

## 1. 创建新目录

在 `src/` 目录下为你的微服务创建一个新目录，目录名应当与你的微服务名称一致。

## 2. 添加源代码

将微服务的源代码放入新建的目录中。该目录的结构应遵循现有微服务的约定。例如，一个基于 Python 的服务至少应包含以下文件：

- `README.md`：服务的说明和文档。
- `main.py`：应用的入口点。
- `requirements.in`：Python 依赖列表。
- `Dockerfile`：用于将应用容器化。

可以参考现有微服务的写法来获取灵感。

## 3. 创建 Dockerfile

在你的微服务目录中创建 `Dockerfile`。该文件用于定义构建服务容器镜像的步骤。

请参考这个示例，并根据新服务的实际需要进行调整：https://github.com/GoogleCloudPlatform/microservices-demo/blob/main/src/frontend/Dockerfile

## 4. 创建 Kubernetes 清单

在仓库根目录的 `kustomize/components/` 下为你的微服务新建一个目录。在该目录中，为新微服务添加所需的 Kubernetes YAML 文件，通常包括：

- 一个 **Deployment**：用于管理服务的 Pod。
- 一个 **Service**：用于将你的微服务暴露给集群内的其他服务。

请确保遵循现有的命名约定，并且 Deployment 中指定的容器镜像与 `cloudbuild.yaml`、`skaffold.yaml` 中构建的镜像保持一致。

请参考这个示例，并根据新服务的实际需要进行调整：https://github.com/GoogleCloudPlatform/microservices-demo/tree/main/kustomize/components/shopping-assistant

## 5. 更新根目录的 `kustomization.yaml` 文件

将新建的组件添加到根 kustomization 文件中，使部署流程能够识别并纳入它。

文件位置：https://github.com/GoogleCloudPlatform/microservices-demo/blob/main/kustomize/kustomization.yaml

## 6. 更新根目录的 `skaffold.yaml`

将新建的服务添加到根 skaffold 文件中，使镜像能够被正确构建。

文件位置：https://github.com/GoogleCloudPlatform/microservices-demo/blob/main/skaffold.yaml

## 7. 更新 Helm Chart

将新建的服务添加到 Helm Chart 的模板和默认值中。

Chart 位置：https://github.com/GoogleCloudPlatform/microservices-demo/tree/main/helm-chart

## 8. 更新文档

最后，更新项目文档以反映新增的微服务。这可能包括：

- 如果该服务引入了重要的新功能，在根 `README.md` 中新增一节进行说明。
- 更新 `docs/img` 目录下的架构图。
- 如果该服务需要详细解释，在 `docs` 目录下新增一份文档。
