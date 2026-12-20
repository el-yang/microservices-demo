# 让 Online Boutique 应用共享单一会话

默认情况下，部署本示例应用时，Online Boutique 的 `frontend` 会为每个浏览器会话生成一个 `shop_session-id` Cookie。
但你可能希望所有浏览器会话共享同一个 `shop_session-id` Cookie。
这在使用多集群环境时很有用。

## 部署生成单一共享会话的 Online Boutique

要自动化部署共享单一会话的 Online Boutique，可以使用下面的 [Kustomize](../..) 变体。

在本仓库根目录的 `kustomize/` 目录下，执行以下命令：

```bash
kustomize edit add component components/single-shared-session
```

这会更新 `kustomize/kustomization.yaml` 文件，更新后的内容类似：

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- base
components:
- components/single-shared-session
```

你可以运行 `kubectl kustomize .` 在本地渲染这些清单，也可以通过 `kubectl apply -k .` 进行部署。
