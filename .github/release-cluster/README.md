# cymbal-shops.retail.cymbal.dev 的部署清单

本目录包含额外的部署清单，用于在 GKE 上为 cymbal-shops.retail.cymbal.dev 配置 Online Boutique 解决方案。

_注意：在继续之前，Online Boutique 应用应当已经[部署到 online-boutique-release GKE 集群](/docs/releasing/README.md)。_

## 公网静态 IP 地址

创建静态公网 IP 地址：
```
STATIC_IP_NAME=online-boutique-ip # 该名称硬编码在：frontend-ingress.yaml 中
gcloud compute addresses create $STATIC_IP_NAME --global
```

准备好之后，可以获取这个公网 IP 地址并更新你的 DNS：
```
gcloud compute addresses describe $STATIC_IP_NAME \
    --global \
    --format "value(address)"
```

## Cloud Armor

配置 Cloud Armor：
```
SECURITY_POLICY_NAME=online-boutique-security-policy # 该名称硬编码在：backendconfig.yaml 中
gcloud compute security-policies create $SECURITY_POLICY_NAME \
    --description "拦截各类攻击"
gcloud compute security-policies rules create 1000 \
    --security-policy $SECURITY_POLICY_NAME \
    --expression "evaluatePreconfiguredExpr('xss-stable')" \
    --action "deny-403" \
    --description "XSS 攻击过滤"
gcloud compute security-policies rules create 12345 \
    --security-policy $SECURITY_POLICY_NAME \
    --expression "evaluatePreconfiguredExpr('cve-canary')" \
    --action "deny-403" \
    --description "CVE-2021-44228 与 CVE-2021-45046"
gcloud compute security-policies update $SECURITY_POLICY_NAME \
    --enable-layer7-ddos-defense
gcloud compute security-policies update $SECURITY_POLICY_NAME \
    --log-level=VERBOSE
```

## SSL 策略

配置 SSL 策略，以便后续设置从 HTTP 到 HTTPS 的重定向：
```
SSL_POLICY_NAME=online-boutique-ssl-policy # 该名称硬编码在：frontendconfig.yaml 中
gcloud compute ssl-policies create $SSL_POLICY_NAME \
    --profile COMPATIBLE  \
    --min-tls-version 1.0
```

## 部署 Kubernetes 清单

部署当前目录中的 Kubernetes 清单：
```
kubectl apply -f .
```

等待 `ManagedCertificate` 完成预配。这通常需要大约 30 分钟。
```
kubectl get managedcertificates
```

删除此时不再使用的默认 `LoadBalancer` 类型 `Service`：
```
kubectl delete service frontend-external
```

删除此时不再使用的 `loadgenerator` `Deployment`：
```
kubectl delete deployment loadgenerator
```
