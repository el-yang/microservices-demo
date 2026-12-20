# 将 Online Boutique 与 AlloyDB 集成

默认情况下，`cartservice` 将数据保存在集群内的 Redis 数据库中。
使用 GKE 集群之外的全托管数据库服务（例如 [AlloyDB](https://cloud.google.com/alloydb)）可以带来更高的弹性和安全性。

注意：由于 AlloyDB 目前的连接方式限制，你需要从一台能够通过 VPC 访问目标网络的虚拟机（VM）上执行以下所有操作（默认情况下应使用 `default` 网络）。Cloud Shell 不可用，因为传递性的 VPC 对等连接（transitive VPC peering）在此场景下无法工作。

## 预配 AlloyDB 数据库及配套基础设施

搭建所需的环境变量。建议将它们写入 `.bashrc` 或类似文件，因为其中一些变量会被应用自身使用。本 README 中提供了默认值，但所有值都可以修改。尖括号 `<>` 中的内容需要替换。

```bash
# PROJECT_ID 应设置为用于承载本演示的项目 ID
PROJECT_ID=<project_id>

# 选择离你较近且提供 AlloyDB 的区域。可用区域见：https://cloud.google.com/alloydb/docs/locations
REGION=<region>
USE_GKE_GCLOUD_AUTH_PLUGIN=True
ALLOYDB_NETWORK=default
ALLOYDB_SERVICE_NAME=onlineboutique-network-range
ALLOYDB_CLUSTER_NAME=onlineboutique-cluster
ALLOYDB_INSTANCE_NAME=onlineboutique-instance

# **注意：** 主实例与只读副本的 IP 需要在创建实例后设置。下面包含了在 shell 中设置它们的命令，
# 但最好也手动把 IP 地址写入 .bashrc
ALLOYDB_PRIMARY_IP=<实例创建后按下方命令得到的 IP>
ALLOYDB_READ_IP=<实例创建后按下方命令得到的 IP>

ALLOYDB_DATABASE_NAME=carts
ALLOYDB_TABLE_NAME=cart_items
ALLOYDB_USER_GSA_NAME=alloydb-user-sa
ALLOYDB_USER_GSA_ID=${ALLOYDB_USER_GSA_NAME}@${PROJECT_ID}.iam.gserviceaccount.com
CARTSERVICE_KSA_NAME=cartservice
ALLOYDB_SECRET_NAME=alloydb-secret

# 为了便于在 CLI 中直接运行 psql，需要设置 PGPASSWORD。
# 该值应与上面 Secret 中保存的值一致
PGPASSWORD=<password>
```

可按以下说明预配 AlloyDB 实例：
```bash
gcloud services enable alloydb.googleapis.com
gcloud services enable servicenetworking.googleapis.com
gcloud services enable secretmanager.googleapis.com

# 将数据库凭据保存到 Secret 中。把 <password> 替换为你希望用作数据库凭据的内容。
# 密码中不要使用 $ 符号。
echo <password> | gcloud secrets create ${ALLOYDB_SECRET_NAME} --data-file=-

# 配置所需的服务连接
gcloud compute addresses create ${ALLOYDB_SERVICE_NAME} \
    --global \
    --purpose=VPC_PEERING \
    --prefix-length=16 \
    --description="Online Boutique 私有服务" \
    --network=${ALLOYDB_NETWORK}

gcloud services vpc-peerings connect \
    --service=servicenetworking.googleapis.com \
    --ranges=${ALLOYDB_SERVICE_NAME} \
    --network=${ALLOYDB_NETWORK}

gcloud alloydb clusters create ${ALLOYDB_CLUSTER_NAME} \
    --region=${REGION} \
    --password=${PGPASSWORD} \
    --disable-automated-backup \
    --network=${ALLOYDB_NETWORK}

gcloud alloydb instances create ${ALLOYDB_INSTANCE_NAME} \
    --cluster=${ALLOYDB_CLUSTER_NAME} \
    --region=${REGION} \
    --cpu-count=4 \
    --instance-type=PRIMARY
    
gcloud alloydb instances create ${ALLOYDB_INSTANCE_NAME}-replica \
    --cluster=${ALLOYDB_CLUSTER_NAME} \
    --region=${REGION} \
    --cpu-count=4 \
    --instance-type=READ_POOL \
    --read-pool-node-count=2

# 需要获取并保存主实例和只读副本的 IP 地址
# 别忘了把这两个值写入环境变量以供后续使用。
ALLOYDB_PRIMARY_IP=gcloud alloydb instances list --region=${REGION} --cluster=${ALLOYDB_CLUSTER_NAME} --filter="INSTANCE_TYPE:PRIMARY" --format=flattened | sed -nE "s/ipAddress:/s*(.*)//1/p"
ALLOYDB_READ_IP=gcloud alloydb instances list --region=${REGION} --cluster=${ALLOYDB_CLUSTER_NAME} --filter="INSTANCE_TYPE:READ_POOL" --format=flattened | sed -nE "s/ipAddress:/s*(.*)//1/p"

psql -h ${ALLOYDB_PRIMARY_IP} -U postgres -c "CREATE DATABASE ${ALLOYDB_DATABASE_NAME}"
psql -h ${ALLOYDB_PRIMARY_IP} -U postgres -d ${ALLOYDB_DATABASE_NAME} -c "CREATE TABLE ${ALLOYDB_TABLE_NAME} (userId text, productId text, quantity int, PRIMARY KEY(userId, productId))"
psql -h ${ALLOYDB_PRIMARY_IP} -U postgres -d ${ALLOYDB_DATABASE_NAME} -c "CREATE INDEX cartItemsByUserId ON ${ALLOYDB_TABLE_NAME}(userId)"
```

_注意：创建 AlloyDB 实例可能需要 20 分钟以上。_

## 授予 `cartservice` 的服务账号访问 AlloyDB 数据库的权限

**重要说明：** 你的 GKE 集群应已[启用 Workload Identity](https://cloud.google.com/kubernetes-engine/docs/how-to/workload-identity#enable)。

作为良好实践，我们来创建一个专用的最小权限 Google 服务账号，使 `cartservice` 能够与 AlloyDB 数据库通信，并从 Secret Manager 中获取数据库密码：
```bash
gcloud iam service-accounts create ${ALLOYDB_USER_GSA_NAME} \
    --display-name=${ALLOYDB_USER_GSA_NAME}

gcloud projects add-iam-policy-binding ${PROJECT_ID} --member=serviceAccount:${ALLOYDB_USER_GSA_ID} --role=roles/alloydb.client
gcloud projects add-iam-policy-binding ${PROJECT_ID} --member=serviceAccount:${ALLOYDB_USER_GSA_ID} --role=roles/secretmanager.secretAccessor

gcloud iam service-accounts add-iam-policy-binding ${ALLOYDB_USER_GSA_ID} \
    --member "serviceAccount:${PROJECT_ID}.svc.id.goog[default/${CARTSERVICE_KSA_NAME}]" \
    --role roles/iam.workloadIdentityUser
```

## 部署连接到 AlloyDB 数据库的 Online Boutique

要自动化部署集成了 AlloyDB 的 Online Boutique，可以使用下面的 [Kustomize](../..) 变体。

在本仓库根目录的 `kustomize/` 目录下，执行以下命令：
```bash
kustomize edit add component components/alloydb
```
_**注意：** 该 Kustomize 组件还会移除不再使用的 `redis-cart` `Deployment` 和 `Service`。_

这会更新 `kustomize/kustomization.yaml` 文件，更新后的内容类似：
```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- base
components:
- components/alloydb
```

更新当前的 Kustomize 清单，使其指向这个 AlloyDB 数据库。
```bash
sed -i "s/PROJECT_ID_VAL/${PROJECT_ID}/g" components/alloydb/kustomization.yaml
sed -i "s/ALLOYDB_PRIMARY_IP_VAL/${ALLOYDB_PRIMARY_IP}/g" components/alloydb/kustomization.yaml
sed -i "s/ALLOYDB_USER_GSA_ID/${ALLOYDB_USER_GSA_ID}/g" components/alloydb/kustomization.yaml
sed -i "s/ALLOYDB_DATABASE_NAME_VAL/${ALLOYDB_DATABASE_NAME}/g" components/alloydb/kustomization.yaml
sed -i "s/ALLOYDB_TABLE_NAME_VAL/${ALLOYDB_TABLE_NAME}/g" components/alloydb/kustomization.yaml
sed -i "s/ALLOYDB_SECRET_NAME_VAL/${ALLOYDB_SECRET_NAME}/g" components/alloydb/kustomization.yaml
```

你可以运行 `kubectl kustomize .` 在本地渲染这些清单，也可以通过 `kubectl apply -k .` 进行部署。

## 额外的清理步骤
```bash
gcloud compute addresses delete ${ALLOYDB_SERVICE_NAME} --global

# 加上 --force 会自动清理集群内的实例
gcloud alloydb clusters delete ${ALLOYDB_CLUSTER_NAME} --force --region ${REGION}

gcloud iam service-accounts delete ${ALLOYDB_USER_GSA_ID}

gcloud secrets delete ${ALLOYDB_SECRET_NAME}
```
