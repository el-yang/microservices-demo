# 移除 Online Boutique 前端的公网暴露

默认情况下，部署 Online Boutique 时会部署一个名为 `frontend-external`、类型为 `LoadBalancer` 的 `Service`，并为其分配公网可访问的 IP 地址。
但你可能不希望把这个示例应用公开暴露出去。

## 部署不带默认公网端点的 Online Boutique

要自动化部署不带默认公网端点的 Online Boutique，可以使用下面的 [Kustomize](../..) 变体。

在本仓库根目录的 `kustomize/` 目录下，执行以下命令：

```bash
kustomize edit add component components/non-public-frontend
```

这会更新 `kustomize/kustomization.yaml` 文件，更新后的内容类似：

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- base
components:
- components/non-public-frontend
```

你可以运行 `kubectl kustomize .` 在本地渲染这些清单，也可以通过 `kubectl apply -k .` 进行部署。
