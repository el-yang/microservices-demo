# 更新 Online Boutique 应用的容器镜像标签

默认情况下，Online Boutique 应用指向最新的发布版本（版本列表见[此处](https://github.com/GoogleCloudPlatform/microservices-demo/releases)）。你可能需要修改该镜像标签以指向某个特定版本，本 Kustomize 变体可以帮助你完成配置。

## 通过 Kustomize 修改默认容器镜像标签

要自动化部署使用特定容器镜像标签的 Online Boutique，可以使用下面的 [Kustomize](../..) 变体。

在本仓库根目录的 `kustomize/` 目录下，执行以下命令：

```bash
TAG=v1.0.0
sed -i "s/CONTAINER_IMAGES_TAG/$TAG/g" components/container-images-tag/kustomization.yaml
kustomize edit add component components/container-images-tag
```

_注意：该 Kustomize 组件会更新所有 `Deployment` 的 `image:` 字段中的容器镜像标签。_

这会更新 `kustomize/kustomization.yaml` 文件，更新后的内容类似：

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- base
components:
- components/container-images-tag
```

你可以运行 `kubectl kustomize .` 在本地渲染这些清单，也可以通过 `kubectl apply -k .` 进行部署。

**重要说明：** 如果与其他变体组合使用，请注意以下几点：

- 应当放在 `components/container-images-registry` 之前

例如，正确的顺序如下：

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- base
components:
- components/container-images-tag
- components/container-images-registry
```
