# 将 Online Boutique 与 Memorystore（Redis）集成

默认情况下，`cartservice` 应用将数据序列化保存在集群内的 Redis 数据库中。使用 GKE 集群之外的数据库（例如 Google Cloud Memorystore（Redis）这样的托管服务）可以带来更高的弹性和安全性。

![使用 Memorystore 的架构图](/docs/img/memorystore.png)

## 预配 Memorystore（Redis）实例

重要说明：

- 只有与实例位于同一区域、使用同一网络的 GKE 集群，才能连接到该 Memorystore（Redis）实例。
- 未启用 VPC-native/IP 别名（IP aliasing）的 GKE 集群无法连接到 Memorystore（Redis）实例。

可按以下说明预配 Memorystore（Redis）实例：

```bash
ZONE="<your-GCP-zone>"
REGION="<your-GCP-region>"

gcloud services enable redis.googleapis.com

gcloud redis instances create redis-cart \
    --size=1 \
    --region=${REGION} \
    --zone=${ZONE} \
    --redis-version=redis_7_0
```

_注意：本仓库中也提供了与 GKE 集群一同预配 Memorystore（Redis）实例的 Terraform 脚本，更多信息见[此处](/terraform)。_

## 部署连接到 Memorystore（Redis）实例的 Online Boutique

要自动化部署集成了 Memorystore（Redis）的 Online Boutique，可以使用下面的 [Kustomize](../..) 变体。

在本仓库根目录的 `kustomize/` 目录下，执行以下命令：

```bash
kustomize edit add component components/memorystore
```

_注意：该 Kustomize 组件还会移除不再使用的 `redis-cart` `Deployment` 和 `Service`。_

这会更新 `kustomize/kustomization.yaml` 文件，更新后的内容类似：

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- base
components:
- components/memorystore
```

更新当前的 Kustomize 清单，使其指向这个 Memorystore（Redis）实例。

```bash
REDIS_IP=$(gcloud redis instances describe redis-cart --region=${REGION} --format='get(host)')
REDIS_PORT=$(gcloud redis instances describe redis-cart --region=${REGION} --format='get(port)')
sed -i "s/REDIS_CONNECTION_STRING/${REDIS_IP}:${REDIS_PORT}/g" components/memorystore/kustomization.yaml
```

你可以运行 `kubectl kustomize .` 在本地渲染这些清单，也可以通过 `kubectl apply -k .` 进行部署。

## 参考资源

- [从 Google Kubernetes Engine 集群连接到 Redis 实例](https://cloud.google.com/memorystore/docs/redis/connect-redis-instance-gke)
- [无缝加密服务网格中任意应用到 Memorystore（Redis）的流量](https://medium.com/google-cloud/64b71969318d)
