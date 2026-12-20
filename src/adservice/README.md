# 广告服务（Ad Service）

广告服务根据上下文关键词提供广告。如果未提供任何上下文关键词，则返回随机广告。

## 本地构建

广告服务使用 gradlew 进行编译/安装/分发。Gradle Wrapper 已包含在源码中。要构建广告服务，请运行：

```
./gradlew installDist
```
它会生成可执行脚本 `src/adservice/build/install/hipstershop/bin/AdService`。

### 升级 Gradle 版本
如果你需要升级 Gradle 版本，请运行：

```
./gradlew wrapper --gradle-version <new-version>
```

## 构建 Docker 镜像

在 `src/adservice/` 目录下运行：

```
docker build ./
```
