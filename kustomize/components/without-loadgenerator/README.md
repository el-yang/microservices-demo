# 排除 loadgenerator

默认情况下，部署 Online Boutique 时也会一并部署它的 [loadgenerator（负载生成器）](/src/loadgenerator/)。

你可以使用这个 Kustomize 组件排除 loadgenerator。

注意：本 Kustomize 组件尚未与依赖 loadgenerator 的[其他 Kustomize 组件](/kustomize/components/)一起测试过。

## 使用本组件

在本仓库根目录的 `kustomize/` 目录下，执行以下命令：

```bash
kustomize edit add component components/without-loadgenerator
```

这会更新 `kustomize/kustomization.yaml` 文件，更新后的内容类似：

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- base
components:
- components/without-loadgenerator
```

之后你可以用 `kubectl apply -k .` 将 Online Boutique 与该组件一并部署到集群。如果只想渲染 YAML 清单（而不部署到集群），请运行 `kubectl kustomize .`。

关于 Online Boutique 的 kustomize 组件，更多内容请参阅 [/kustomize](/kustomize#readme)。
