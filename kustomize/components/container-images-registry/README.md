# 更新 Online Boutique 应用的容器镜像仓库

默认情况下，Online Boutique 各服务的容器镜像从公共镜像仓库（`us-central1-docker.pkg.dev/online-boutique-ci/microservices-demo`）拉取。最佳实践之一是将这些容器镜像存放在你自己的私有镜像仓库中。本目录中的 Kustomize 变体可以帮助你使用私有镜像仓库。

## 通过 Kustomize 修改默认容器镜像仓库

要自动化部署集成了自有镜像仓库的 Online Boutique，可以使用下面的 [Kustomize](../..) 变体。

在本仓库根目录的 `kustomize/` 目录下，执行以下命令：

```bash
REGISTRY=my-registry # 示例：us-central1-docker.pkg.dev/my-project/my-directory
sed -i "s|CONTAINER_IMAGES_REGISTRY|${REGISTRY}|g" components/container-images-registry/kustomization.yaml
kustomize edit add component components/container-images-registry
```

_注意：该 Kustomize 组件会替换所有 `Deployment` 的 `image:` 字段中的容器镜像仓库地址。_

这会更新 `kustomize/kustomization.yaml` 文件，更新后的内容类似：

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- base
components:
- components/container-images-registry
```

你可以（可选地）运行 `kubectl kustomize .` 在本地渲染这些清单，
也可以通过运行 `kubectl apply -k .` 进行部署。
