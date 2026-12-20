# 为 Online Boutique 容器镜像的标签添加后缀

你可能希望为 Online Boutique 容器镜像标签添加后缀以指向某个特定版本。
本目录中的 Kustomize 组件可以帮你实现这一点。

## 通过 Kustomize 为容器镜像标签添加后缀

要自动化部署在容器镜像标签后附加后缀的 Online Boutique，可以使用下面的 [Kustomize](../..) 变体。

在本仓库根目录的 `kustomize/` 目录下，执行以下命令：

```bash
SUFFIX=-my-suffix
sed -i "s/CONTAINER_IMAGES_TAG_SUFFIX/$SUFFIX/g" components/container-images-tag-suffix/kustomization.yaml
kustomize edit add component components/container-images-tag-suffix
```

_注意：该 Kustomize 组件会在所有 `Deployment` 的 `image:` 字段中的容器镜像标签后添加后缀。_

这会更新 `kustomize/kustomization.yaml` 文件，更新后的内容类似：

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- base
components:
- components/container-images-tag-suffix
```

你可以运行 `kubectl kustomize . | sed "s/$SUFFIX$SUFFIX/$SUFFIX/g"` 在本地渲染这些清单，也可以通过 `kubectl kustomize . | sed "s/$SUFFIX$SUFFIX/$SUFFIX/g" | kubectl apply -f` 进行部署。

_注意：对于这个变体，单独使用 `kubectl apply -k .` 是不行的，因为 Kustomize 目前存在一个[已知问题](https://github.com/kubernetes-sigs/kustomize/issues/4814)：`tagSuffix` 会被重复添加。上面的 `sed "s/$SUFFIX$SUFFIX/$SUFFIX/g"` 命令是临时规避方案。_

## 与其他 Kustomize 组件组合使用

如果要将此 Kustomize 组件与其他变体组合使用，请注意以下几点：

- `components/container-images-tag-suffix` 应放在 `components/container-images-registry` 之前
- `components/container-images-tag-suffix` 应放在 `components/container-images-tag` 之后

例如，正确的顺序如下：

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- base
components:
- components/container-images-tag
- components/container-images-tag-suffix
- components/container-images-registry
```
