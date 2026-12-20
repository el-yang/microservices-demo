# 自定义 Online Boutique 的基础 URL

该组件允许你修改 Online Boutique 应用的基础 URL。默认情况下，应用使用根路径（"/"）作为基础 URL。此定制项会将基础 URL 设置为 "/online-boutique"，并相应更新健康检查路径。

## 它做了什么

1. 将 frontend 部署的 `BASE_URL` 环境变量设置为 "/online-boutique"。
2. 将存活探针（liveness probe）路径更新为 "/online-boutique/_healthz"。
3. 将就绪探针（readiness probe）路径更新为 "/online-boutique/_healthz"。

## 如何使用

要应用此定制项，可以使用 Kustomize 将该组件加入你的部署。

在本仓库根目录的 `kustomize/` 目录下，执行以下命令：

```bash
kustomize edit add component components/custom-base-url
```

这会更新 `kustomize/kustomization.yaml` 文件，更新后的内容类似：

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- base
components:
- components/custom-base-url
```

## 渲染与部署

你可以运行以下命令在本地渲染这些清单：

```bash
kubectl kustomize .
```

要部署定制后的应用，运行：

```bash
kubectl apply -k .
```

## 自定义基础 URL

如果你想使用其他基础 URL，可以修改 kustomization.yaml 文件中的 `value` 字段。请确保同时更新以下三处：

1. `BASE_URL` 环境变量
2. 存活探针路径
3. 就绪探针路径

例如，要将基础 URL 改为 "/shop"，应将各值修改为：

```yaml
value: /shop
value: /shop/_healthz
value: /shop/_healthz
```

注意：修改基础 URL 后，请确保同步更新应用内部的链接或引用，使其使用新的基础 URL。
