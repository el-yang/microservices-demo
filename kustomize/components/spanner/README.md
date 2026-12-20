# 将 Online Boutique 与 Spanner 集成

默认情况下，`cartservice` 将数据保存在集群内的 Redis 数据库中。
使用 GKE 集群之外的全托管数据库服务（例如 [Google Cloud Spanner](https://cloud.google.com/spanner)）可以带来更高的弹性和安全性。

## 预配一个 Spanner 数据库

可按以下说明预配 Spanner 实例：

```bash
gcloud services enable spanner.googleapis.com

SPANNER_REGION_CONFIG="<your-spanner-region-config-name>" # 例如 "regional-us-east5"
SPANNER_INSTANCE_NAME=onlineboutique

gcloud spanner instances create ${SPANNER_INSTANCE_NAME} \
    --description="online boutique shopping cart" \
    --config ${SPANNER_REGION_CONFIG} \
    --instance-type free-instance
```

_注意：使用最新版本的 `gcloud` 时，我们将创建一个免费的 Spanner 实例。_

可按以下说明预配 Spanner 数据库：

```bash
SPANNER_DATABASE_NAME=carts

gcloud spanner databases create ${SPANNER_DATABASE_NAME} \
    --instance ${SPANNER_INSTANCE_NAME} \
    --database-dialect GOOGLE_STANDARD_SQL \
    --ddl "CREATE TABLE CartItems (userId STRING(1024), productId STRING(1024), quantity INT64) PRIMARY KEY (userId, productId); CREATE INDEX CartItemsByUserId ON CartItems(userId);"
```

## 授予 `cartservice` 的服务账号访问 Spanner 数据库的权限

**重要说明：** 你的 GKE 集群应已[启用 Workload Identity](https://cloud.google.com/kubernetes-engine/docs/how-to/workload-identity#enable)。

作为良好实践，我们来创建一个专用的最小权限 Google 服务账号，供 `cartservice` 与 Spanner 数据库通信：

```bash
PROJECT_ID=<your-project-id>
SPANNER_DB_USER_GSA_NAME=spanner-db-user-sa
SPANNER_DB_USER_GSA_ID=${SPANNER_DB_USER_GSA_NAME}@${PROJECT_ID}.iam.gserviceaccount.com
ONLINEBOUTIQUE_NAMESPACE=default
CARTSERVICE_KSA_NAME=cartservice

gcloud iam service-accounts create ${SPANNER_DB_USER_GSA_NAME} \
    --display-name=${SPANNER_DB_USER_GSA_NAME}

gcloud spanner databases add-iam-policy-binding ${SPANNER_DATABASE_NAME} \
    --member "serviceAccount:${SPANNER_DB_USER_GSA_ID}" \
    --role roles/spanner.databaseUser

gcloud iam service-accounts add-iam-policy-binding ${SPANNER_DB_USER_GSA_ID} \
    --member "serviceAccount:${PROJECT_ID}.svc.id.goog[${ONLINEBOUTIQUE_NAMESPACE}/${CARTSERVICE_KSA_NAME}]" \
    --role roles/iam.workloadIdentityUser
```

## 部署连接到 Spanner 数据库的 Online Boutique

要自动化部署集成了 Spanner 的 Online Boutique，可以使用下面的 [Kustomize](../..) 变体。

在本仓库根目录的 `kustomize/` 目录下，执行以下命令：

```bash
kustomize edit add component components/spanner
```

_注意：该 Kustomize 组件还会移除不再使用的 `redis-cart` `Deployment` 和 `Service`。_

这会更新 `kustomize/kustomization.yaml` 文件，更新后的内容类似：

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- base
components:
- components/spanner
```

更新当前的 Kustomize 清单，使其指向这个 Spanner 数据库。

```bash
sed -i "s/SPANNER_PROJECT/${PROJECT_ID}/g" components/spanner/kustomization.yaml
sed -i "s/SPANNER_INSTANCE/${SPANNER_INSTANCE_NAME}/g" components/spanner/kustomization.yaml
sed -i "s/SPANNER_DATABASE/${SPANNER_DATABASE_NAME}/g" components/spanner/kustomization.yaml
sed -i "s/SPANNER_DB_USER_GSA_ID/${SPANNER_DB_USER_GSA_ID}/g" components/spanner/kustomization.yaml
```

你可以运行 `kubectl kustomize .` 在本地渲染这些清单，也可以通过 `kubectl apply -k .` 进行部署。

## 关于 Spanner 连接环境变量的说明

如果存在以下环境变量，`cartservice` 会使用它们：

- `SPANNER_INSTANCE`：未指定时默认为 `onlineboutique`。
- `SPANNER_DATABASE`：未指定时默认为 `carts`。
- `SPANNER_CONNECTION_STRING`：默认为 `projects/${SPANNER_PROJECT}/instances/${SPANNER_INSTANCE}/databases/${SPANNER_DATABASE}`。如果显式定义了该变量，其他环境变量都会被忽略。

## 参考资源

- [为 Online Boutique 示例应用使用 Google Cloud Spanner](https://medium.com/google-cloud/f7248e077339)
