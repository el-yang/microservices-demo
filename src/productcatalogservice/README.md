# productcatalogservice（商品目录服务）

运行以下命令将依赖恢复到 `vendor/` 目录：

    go mod vendor

## 动态目录重载 / 人为延迟

本服务有一个“动态目录重载”功能，它是有意设计成实现得不太好的。
这个功能的目标是让你修改 `products.json` 文件后，无需重启服务即可使改动生效。

然而，这个功能存在缺陷：实际上它会在每次请求时都重新加载目录，从而给前端带来明显的延迟。这种延迟也会体现在性能剖析工具中：`parseCatalog` 函数会占用超过 80% 的 CPU 时间。

你可以通过发送 `USR1` 信号来触发该功能（以及相应的延迟），并在需要时通过发送 `USR2` 信号将其关闭：

```
# 触发该缺陷
kubectl exec \
    $(kubectl get pods -l app=productcatalogservice -o jsonpath='{.items[0].metadata.name}') \
    -c server -- kill -USR1 1
# 关闭该缺陷
kubectl exec \
    $(kubectl get pods -l app=productcatalogservice -o jsonpath='{.items[0].metadata.name}') \
    -c server -- kill -USR2 1
```

## 延迟注入

本服务有一个 `EXTRA_LATENCY` 环境变量。它会在每次调用服务器时注入一段指定 [time.Duration](https://golang.org/pkg/time/#ParseDuration) 的休眠时间。

例如，设置 `EXTRA_LATENCY="5.5s"` 会让每次请求休眠 5.5 秒。
