# ./kubernetes-manifests

:warning: 本目录中提供的 Kubernetes 清单不能直接部署到集群。它们需要配合 `skaffold` 命令使用，由 skaffold 填入正确的 `image:` 标签。

请使用 [/release](/release) 目录中的清单，那里已经配置好了预构建的公共镜像。
