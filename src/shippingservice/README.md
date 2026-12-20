# 配送服务（Shipping Service）

配送服务提供运费报价、物流跟踪号，以及订单履约和配送流程的模拟体验。

## 本地

运行以下命令将依赖恢复到 `vendor/` 目录：

    dep ensure --vendor-only

## 构建

在 `src/shippingservice` 目录下运行：

```
docker build ./
```

## 测试

```
go test .
```
