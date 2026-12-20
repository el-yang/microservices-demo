# 使用网络策略加固 Online Boutique

你可以使用 [NetworkPolicy（网络策略）](https://kubernetes.io/docs/concepts/services-networking/network-policies/)来管控集群中 Pod 与 Service 之间的通信。

要在 Google Kubernetes Engine（GKE）中使用 `NetworkPolicy`，你需要一个已启用网络策略强制执行的 GKE 集群，推荐做法是使用 [GKE Dataplane V2](https://cloud.google.com/kubernetes-engine/docs/how-to/dataplane-v2)。

要在 [minikube](https://minikube.sigs.k8s.io/docs/start/) 等本地集群上使用 `NetworkPolicy`，你需要换用支持 `NetworkPolicy` 的 CNI 插件，例如 [Calico](https://projectcalico.docs.tigera.io/getting-started/kubernetes/minikube)。要运行带 Calico 的 minikube 集群，请执行 `minikube start --cni=calico`。按照设计，minikube 默认的 CNI [Kindnet](https://github.com/aojea/kindnet) 并不支持网络策略。

## 通过 Kustomize 部署带有 `NetworkPolicy` 的 Online Boutique

要自动化部署集成了细粒度 `NetworkPolicy`（每个 `Deployment` 一条）的 Online Boutique，可以使用下面的 [Kustomize](../..) 变体。

在本仓库根目录的 `kustomize/` 目录下，执行以下命令：

```bash
kustomize edit add component components/network-policies
```

这会更新 `kustomize/kustomization.yaml` 文件，更新后的内容类似：

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- base
components:
- components/network-policies
```

你可以运行 `kubectl kustomize .` 在本地渲染这些清单，也可以通过 `kubectl apply -k .` 进行部署。

部署完成后，可以验证 `NetworkPolicy` 是否已成功部署：

```bash
kubectl get networkpolicy
```

输出类似：

```output
NAME                    POD-SELECTOR                AGE
adservice               app=adservice               2m58s
cartservice             app=cartservice             2m58s
checkoutservice         app=checkoutservice         2m58s
currencyservice         app=currencyservice         2m58s
deny-all                <none>                      2m58s
emailservice            app=emailservice            2m58s
frontend                app=frontend                2m58s
loadgenerator           app=loadgenerator           2m58s
paymentservice          app=paymentservice          2m58s
productcatalogservice   app=productcatalogservice   2m58s
recommendationservice   app=recommendationservice   2m58s
redis-cart              app=redis-cart              2m58s
shippingservice         app=shippingservice         2m58s
```

_注意：这些 `NetworkPolicy` 的 `Egress`（出站）规则是完全放开的。这是有意为之，因为需要考虑多种出站目的地，例如 Kubernetes DNS、Istio 控制平面（`istiod`）、Cloud Trace API、Cloud Profiler API 等。_

## 相关资源

- [GKE Dataplane V2 发布公告](https://cloud.google.com/blog/products/containers-kubernetes/bringing-ebpf-and-cilium-to-google-kubernetes-engine)
- [Kubernetes 网络策略](https://kubernetes.io/docs/concepts/services-networking/network-policies/)
- [Kubernetes 网络策略示例集](https://github.com/ahmetb/kubernetes-network-policy-recipes)
- [网络策略日志](https://cloud.google.com/kubernetes-engine/docs/how-to/network-policy-logging)
