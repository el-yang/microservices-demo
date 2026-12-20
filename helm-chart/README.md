# Online Boutique 的 Helm Chart

如果你希望通过 Helm Chart 部署 Online Boutique，可以参考以下说明。

**警告：** Online Boutique 的 Helm Chart 目前仍处于实验阶段。如果你有反馈或遇到问题，请在 [GitHub Issue #1319](https://github.com/GoogleCloudPlatform/microservices-demo/issues/1319) 中告诉我们，或[新建一个 GitHub Issue](https://github.com/GoogleCloudPlatform/microservices-demo/issues/new/choose)。

部署 Online Boutique 的默认配置：
```sh
helm upgrade onlineboutique oci://us-docker.pkg.dev/online-boutique-ci/charts/onlineboutique \
    --install
```

部署 Online Boutique 的高级场景：
```sh
helm upgrade onlineboutique oci://us-docker.pkg.dev/online-boutique-ci/charts/onlineboutique \
    --install \
    --create-namespace \
    --set images.repository=us-docker.pkg.dev/my-project/microservices-demo \
    --set frontend.externalService=false \
    --set redis.create=false \
    --set cartservice.database.type=spanner \
    --set cartservice.database.connectionString=projects/my-project/instances/onlineboutique/databases/carts \
    --set serviceAccounts.create=true \
    --set authorizationPolicies.create=true \
    --set networkPolicies.create=true \
    --set sidecars.create=true \
    --set frontend.virtualService.create=true \
    --set 'serviceAccounts.annotations.iam\.gke\.io/gcp-service-account=spanner-db-user@my-project.iam.gserviceaccount.com' \
    --set serviceAccounts.annotationsOnlyForCartservice=true \
    -n onlineboutique
```

完整的配置项列表请参阅 [values.yaml](./values.yaml)。

你也可以在以下博客中找到高级场景的示例：
- [Online Boutique 示例的 Helm Chart：借助服务网格与 GitOps 简化高级安全场景的搭建](https://medium.com/google-cloud/246119e46d53)
- [Kubernetes 1.24+ 中的 gRPC 健康探针](https://medium.com/google-cloud/b5bd26253a4c)
- [为 Online Boutique 示例使用 Google Cloud Spanner](https://medium.com/google-cloud/f7248e077339)
