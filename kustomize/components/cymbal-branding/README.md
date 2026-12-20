# 将 Online Boutique 主题切换为 Cymbal Shops 品牌

默认情况下，部署本示例应用时会使用 “Online Boutique” 品牌（标志与文案）。
但你可能希望改用 Google Cloud 的虚构公司 —— _Cymbal Shops_。

要使用 “Cymbal Shops” 品牌，请在 `frontend` Deployment 的 Kubernetes 清单（`.yaml`）中，将环境变量 `CYMBAL_BRANDING` 设置为 `"true"`。

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: frontend
spec:
  ...
  template:
    ...
    spec:
      ...
      containers:
          ...
          env:
            ...
          - name: CYMBAL_BRANDING
            value: "true"
```

## 通过 Kustomize 部署使用 Cymbal Shops 品牌的 Online Boutique

要自动化部署使用 Cymbal Shops 品牌的 Online Boutique，可以使用下面的 [Kustomize](../..) 变体。

在本仓库根目录的 `kustomize/` 目录下，执行以下命令：

```bash
kustomize edit add component components/cymbal-branding
```

这会更新 `kustomize/kustomization.yaml` 文件，更新后的内容类似：

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- base
components:
- components/cymbal-branding
```

你可以运行 `kubectl kustomize .` 在本地渲染这些清单，也可以通过 `kubectl apply -k .` 进行部署。
