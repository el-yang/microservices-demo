# 基于 Istio 的服务网格

你可以使用 [Istio](https://istio.io) 启用[服务网格功能](https://cloud.google.com/service-mesh/docs/overview)，例如流量管理、可观测性与安全性。Istio 可以通过 Cloud Service Mesh（CSM）、开源（OSS）的 `istioctl` 工具或其他 Istio 提供方来预配。之后，你可以为各个命名空间打上标签以启用 sidecar 注入，并配置 Istio 网关来替代 `frontend-external` 负载均衡器。

# 环境准备

以下 CLI 工具需要安装并位于 `PATH` 中：

- `gcloud`
- `kubectl`
- `kustomize`
- `istioctl`（可选）

1. 设置一些默认环境变量。

   ```sh
   PROJECT_ID="<your-project-id>"
   REGION="<your-google-cloud-region"
   CLUSTER_NAME="online-boutique"
   gcloud config set project $PROJECT_ID
   ```

# 预配 GKE 集群

1. 创建一个 Autopilot GKE 集群。

   ```sh
   gcloud container clusters create-auto $CLUSTER_NAME \
     --location=$REGION \
     --labels dev-tutorial=online-boutique
   ```

   为了充分发挥服务网格的能力，需要启用 [GKE Workload Identity](https://cloud.google.com/kubernetes-engine/docs/how-to/workload-identity) 以及 [Kubernetes Gateway API 资源定义](https://cloud.google.com/kubernetes-engine/docs/how-to/deploying-gateways)。Autopilot 会自动帮我们处理这些。

1. 将 kubectl 上下文切换到新建的集群。

   ```sh
   gcloud container clusters get-credentials $CLUSTER_NAME \
     --region $REGION
   ```

# 预配并配置 Istio 服务网格

## （方案 A）使用 Cloud Service Mesh 预配托管版 Istio

Cloud Service Mesh（CSM）提供了一种包含全托管控制平面与数据平面的服务网格体验。推荐的 [CSM 安装方式](https://cloud.google.com/service-mesh/docs/onboarding/provision-control-plane)使用了 [fleet 管理（fleet management）](https://cloud.google.com/kubernetes-engine/fleet-management/docs/fleet-creation)。

1. 启用 Cloud Service Mesh 与 GKE Enterprise API。

   ```sh
   gcloud services enable mesh.googleapis.com anthos.googleapis.com
   ```

1. 在整个 fleet 范围内启用服务网格支持。

   ```sh
   gcloud container fleet mesh enable
   ```

1. 将 GKE 集群注册到 fleet。

   ```sh
   gcloud container clusters update $CLUSTER_NAME \
     --location $REGION \
     --fleet-project $PROJECT_ID
   ```

1. 启用集群内服务网格功能的自动管理。

   ```sh
   gcloud container fleet mesh update \
     --management automatic \
     --memberships $CLUSTER_NAME \
     --project $PROJECT_ID \
     --location $REGION
   ```

1. 为 `default` 命名空间添加 Istio 注入标签。

   ```sh
   kubectl label namespace default \
     istio.io/rev- istio-injection=enabled --overwrite
   ```

1. 确认服务网格已完成全部预配。控制平面与数据平面就绪需要几分钟时间。

   ```sh
   gcloud container fleet mesh describe
   ```

   输出应与下面类似：
   ```
   createTime: '2024-09-18T15:52:36.133664725Z'
   fleetDefaultMemberConfig:
     mesh:
       management: MANAGEMENT_AUTOMATIC
   membershipSpecs:
     projects/12345/locations/us-central1/memberships/online-boutique:
       mesh:
         management: MANAGEMENT_AUTOMATIC
       origin:
         type: USER
   membershipStates:
     projects/12345/locations/us-central1/memberships/online-boutique:
       servicemesh:
         conditions:
         - code: VPCSC_GA_SUPPORTED
           details: This control plane supports VPC-SC GA.
           documentationLink: http://cloud.google.com/service-mesh/docs/managed/vpc-sc
           severity: INFO
         controlPlaneManagement:
           details:
           - code: REVISION_READY
             details: 'Ready: asm-managed'
           implementation: TRAFFIC_DIRECTOR
           state: ACTIVE
         dataPlaneManagement:
           details:
           - code: OK
             details: Service is running.
           state: ACTIVE
       state:
         code: OK
         description: 'Revision ready for use: asm-managed.'
         updateTime: '2024-09-18T16:30:37.632583401Z'
   name: projects/my-project/locations/global/features/servicemesh
   resourceState:
     state: ACTIVE
   spec: {}
   updateTime: '2024-09-18T16:15:05.957266437Z'
   ```

1. （可选）如果你需要 Certificate Authority Service，可以[按这些说明](https://cloud.google.com/service-mesh/docs/security/certificate-authority-service)进行配置。

## （方案 B）使用 istioctl 预配 Istio

1. 或者，你可以按照[入门指南](https://istio.io/latest/docs/setup/getting-started/)安装开源版本的 Istio。

   ```sh
   # 安装 Istio 1.17 或更高版本
   istioctl install --set profile=minimal -y

   # 为部署 microservices-demo 的 Kubernetes 命名空间启用 sidecar 注入
   kubectl label namespace default istio-injection=enabled

   # 确保 istiod 注入 webhook 的 15017 端口可经由 GKE master 节点访问
   # 否则 replicaset-controller 在尝试创建新 Pod 时可能会被阻塞，并报错：
   #   Error creating: Internal error occurred: failed calling 
   #     webhook "namespace.sidecar-injector.istio.io" ... context deadline exceeded
   gcloud compute firewall-rules list --filter="name~gke-[0-9a-z-]*-master"
   NAME                          NETWORK  DIRECTION  PRIORITY  ALLOW              DENY  DISABLED
   gke-online-boutique-c94d71e8-master  gke-vpc  INGRESS    1000      tcp:10250,tcp:443        False

   # 更新防火墙规则（或新建一条）以放行 webhook 端口 15017
   gcloud compute firewall-rules update gke-online-boutique-c94d71e8-master \
    --allow tcp:10250,tcp:443,tcp:15017
   ```

# 使用 Istio 组件部署 Online Boutique

服务网格与命名空间注入配置完成后，就可以使用 Kustomize 部署 Istio 清单了。如果你打算使用 AuthorizationPolicy，还应当一并启用 [service-accounts 组件](../service-accounts)。

1. 启用 service-mesh-istio 组件。

   ```sh
   cd kustomize/
   kustomize edit add component components/service-mesh-istio
   ```

   这会更新 `kustomize/kustomization.yaml` 文件，更新后的内容类似：
   ```yaml
   apiVersion: kustomize.config.k8s.io/v1beta1
   kind: Kustomization
   resources:
   - base
   components:
   - components/service-mesh-istio
   ```

   _注意：`service-mesh-istio` 组件包含了与 `non-public-frontend` 组件相同的删除补丁。如果在 kustomization.yaml 中同时使用这两个组件，将会导致报错。_

1. 部署清单。

   ```sh
   kubectl apply -k .
   ```

   输出应与下面类似：
   ```
   serviceaccount/adservice created
   serviceaccount/cartservice created
   serviceaccount/checkoutservice created
   serviceaccount/currencyservice created
   serviceaccount/emailservice created
   serviceaccount/frontend created
   serviceaccount/loadgenerator created
   serviceaccount/paymentservice created
   serviceaccount/productcatalogservice created
   serviceaccount/recommendationservice created
   serviceaccount/shippingservice created
   service/adservice created
   service/cartservice created
   service/checkoutservice created
   service/currencyservice created
   service/emailservice created
   service/frontend created
   service/paymentservice created
   service/productcatalogservice created
   service/recommendationservice created
   service/redis-cart created
   service/shippingservice created
   deployment.apps/adservice created
   deployment.apps/cartservice created
   deployment.apps/checkoutservice created
   deployment.apps/currencyservice created
   deployment.apps/emailservice created
   deployment.apps/frontend created
   deployment.apps/loadgenerator created
   deployment.apps/paymentservice created
   deployment.apps/productcatalogservice created
   deployment.apps/recommendationservice created
   deployment.apps/redis-cart created
   deployment.apps/shippingservice created
   gateway.gateway.networking.k8s.io/istio-gateway created
   httproute.gateway.networking.k8s.io/frontend-route created
   serviceentry.networking.istio.io/allow-egress-google-metadata created
   serviceentry.networking.istio.io/allow-egress-googleapis created
   virtualservice.networking.istio.io/frontend created
   ```

# 验证部署是否成功

1. 检查 Pod 与网关是否处于健康、就绪状态。

   ```sh
   kubectl get pods,gateways,services
   ```

   输出应与下面类似：
   ```
   NAME                                         READY   STATUS    RESTARTS   AGE
   pod/adservice-6cbd9794f9-8c4gv               2/2     Running   0          47s
   pod/cartservice-667bbd5f6-84j8v              2/2     Running   0          47s
   pod/checkoutservice-547557f445-bw46n         2/2     Running   0          47s
   pod/currencyservice-6bd8885d9c-2cszv         2/2     Running   0          47s
   pod/emailservice-64997dcf97-8fpsd            2/2     Running   0          47s
   pod/frontend-c54778dcf-wbgmr                 2/2     Running   0          46s
   pod/istio-gateway-istio-8577b948c6-cxl8j     1/1     Running   0          45s
   pod/loadgenerator-ccfd4d598-jh6xj            2/2     Running   0          46s
   pod/paymentservice-79b77cd7c-6hth7           2/2     Running   0          46s
   pod/productcatalogservice-5f75795545-nk5wv   2/2     Running   0          46s
   pod/recommendationservice-56dd4c7df5-gnwwr   2/2     Running   0          46s
   pod/redis-cart-799c85c644-pxsvt              2/2     Running   0          46s
   pod/shippingservice-64f8df74f5-7wllf         2/2     Running   0          45s

   NAME                                              CLASS   ADDRESS          READY   AGE
   gateway.gateway.networking.k8s.io/istio-gateway   istio   35.247.123.146   True    45s

   NAME                            TYPE           CLUSTER-IP      EXTERNAL-IP      PORT(S)                        AGE
   service/adservice               ClusterIP      10.68.231.142   <none>           9555/TCP                       49s
   service/cartservice             ClusterIP      10.68.184.25    <none>           7070/TCP                       49s
   service/checkoutservice         ClusterIP      10.68.177.213   <none>           5050/TCP                       49s
   service/currencyservice         ClusterIP      10.68.249.87    <none>           7000/TCP                       49s
   service/emailservice            ClusterIP      10.68.205.123   <none>           5000/TCP                       49s
   service/frontend                ClusterIP      10.68.94.203    <none>           80/TCP                         48s
   service/istio-gateway-istio     LoadBalancer   10.68.147.158   35.247.123.146   15021:30376/TCP,80:30332/TCP   45s
   service/kubernetes              ClusterIP      10.68.0.1       <none>           443/TCP                        65m
   service/paymentservice          ClusterIP      10.68.114.19    <none>           50051/TCP                      48s
   service/productcatalogservice   ClusterIP      10.68.240.153   <none>           3550/TCP                       48s
   service/recommendationservice   ClusterIP      10.68.117.97    <none>           8080/TCP                       48s
   service/redis-cart              ClusterIP      10.68.189.126   <none>           6379/TCP                       48s
   service/shippingservice         ClusterIP      10.68.221.62    <none>           50051/TCP                      48s
   ```

1. 获取 Istio 网关的外部 IP 地址。

   ```sh
   INGRESS_HOST="$(kubectl get gateway istio-gateway \
       -o jsonpath='{.status.addresses[*].value}')"
   ```

1. 在浏览器中访问前端。

   ```
   http://$INGRESS_HOST
   ```

# 更多基于 Online Boutique 的服务网格演示

- [金丝雀发布（Canary deployment）](https://github.com/GoogleCloudPlatform/istio-samples/tree/master/istio-canary-gke)
- [安全（mTLS、JWT、授权）](https://github.com/GoogleCloudPlatform/istio-samples/tree/master/security-intro)
- [Cloud Operations（Stackdriver）](https://github.com/GoogleCloudPlatform/istio-samples/tree/master/istio-stackdriver)
- [Stackdriver 指标（开源 Istio）](https://github.com/GoogleCloudPlatform/istio-samples/tree/master/stackdriver-metrics)

# 相关资源

- [在 ASM 中部署经典 istio-ingressgateway](https://cloud.google.com/service-mesh/docs/gateways#deploy_gateways)
- [通过 istioctl 卸载 Istio](https://istio.io/latest/docs/setup/install/istioctl/#uninstall-istio)
- [卸载 Cloud Service Mesh](https://cloud.google.com/service-mesh/docs/uninstall)
