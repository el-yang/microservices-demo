# Online Boutique 快速入门

本教程将向你展示如何把 **[Online Boutique](https://github.com/GoogleCloudPlatform/microservices-demo)** 部署到 Kubernetes 集群。

你可以在以下环境中运行 Online Boutique：
- 本地的 **[minikube](https://minikube.sigs.k8s.io/docs/)** 集群（Cloud Shell 实例已内置）
- 一个 **[Google Kubernetes Engine](https://cloud.google.com/kubernetes-engine)** 集群（可使用新建或已有的 [Google Cloud 项目](https://cloud.google.com/resource-manager/docs/creating-managing-projects#creating_a_project)）

让我们开始吧！


## 搭建 Kubernetes 集群

请按照下面的说明，选择 **minikube** 或 **GKE** 之一来搭建 Kubernetes 集群。

### Minikube 操作说明

Minikube 会在 Cloud Shell 中创建一个本地 Kubernetes 集群。

1. 点击编辑器窗口底部状态栏上的 <walkthrough-editor-spotlight spotlightId="minikube-status-bar">minikube</walkthrough-editor-spotlight>。

2. 命令面板会提示你选择要控制的 minikube 集群。选择 **minikube**，然后在下一个提示中，如果集群尚未启动，点击 **Start（启动）**。

3. 如果系统提示，请授权 Cloud Shell 使用你的凭据调用 GCP API。

*minikube 启动可能需要几分钟。*

minikube 启动完成后，你就可以进入下一步了。

### GKE 操作说明

要创建 GKE 集群，你需要**[创建一个 Google Cloud 项目](https://cloud.google.com/resource-manager/docs/creating-managing-projects#creating_a_project)**，或者使用已有项目。

1. 通过 **View > Find Command（查看 > 查找命令）** 打开命令面板。

2. 运行命令 **“Cloud Code: Create GKE cluster”**。

3. 选择你的 GCP 项目。

4. 在 GKE 向导中应用以下配置：
> - 区域（Zone）：us-central1-b
> - 集群名称：onlineboutique
> - 节点数：4
> - 机器类型：e2-standard-2

5. 点击 **Create Cluster（创建集群）**。集群创建成功后，即可进入下一步。


## 在 Kubernetes 上运行

现在你可以在 Kubernetes 集群上运行 Online Boutique 了！

1. 从状态栏启动 <walkthrough-editor-spotlight spotlightId="cloud-code-status-bar">Cloud Code 菜单</walkthrough-editor-spotlight>，然后选择 <walkthrough-editor-spotlight spotlightId="cloud-code-run-on-k8s">Run on Kubernetes（在 Kubernetes 上运行）</walkthrough-editor-spotlight>。

2. 如果系统提示选择 Skaffold 配置（Profile），请选择 **[default]**。

3. 选择 **Yes（是）** 确认当前上下文。

4. 如果你使用的是 GKE 集群，还需要确认容器镜像仓库。

5. 如果系统提示，请授权 Cloud Shell 使用你的凭据调用 GCP API。

Cloud Code 会使用 <walkthrough-editor-open-file filePath="skaffold.yaml">skaffold.yaml</walkthrough-editor-open-file> 中定义的配置来构建和部署应用。*部署完成可能需要几分钟。*

6. 应用运行后，本地 URL 会显示在 <walkthrough-editor-spotlight spotlightId="output">Output（输出）</walkthrough-editor-spotlight> 终端中。

7. 要访问 Online Boutique 前端服务，请点击编辑器窗口右上角的 <walkthrough-spotlight-pointer spotlightId="devshell-web-preview-button" target="cloudshell">Web Preview（网页预览）按钮</walkthrough-spotlight-pointer>。

8. 选择 **Change Port（更改端口）**，输入端口 `4503`，然后点击 **Change and Preview（更改并预览）**。应用会在新窗口中打开。


## 停止应用

要停止运行中的应用：

1. 转到 <walkthrough-editor-spotlight spotlightId="activity-bar-debug">Debug view（调试视图）</walkthrough-editor-spotlight>

2. 点击 **Stop（停止）** 图标。

3. 选择 **Yes（是）** 以清理已部署的资源。

你可以在 Debug 视图中启动、停止和调试应用。

### 清理

如果你已将应用部署到 Google Cloud 项目中的 GKE 集群，请记得删除该集群，以免产生费用。

1. 在活动栏中转到 <walkthrough-editor-spotlight spotlightId="activity-bar-cloud-k8s">Cloud Code - Kubernetes 视图</walkthrough-editor-spotlight>。

2. 在 <walkthrough-editor-spotlight spotlightId="cloud-code-gke-explorer">Google Kubernetes Engine Explorer 标签页</walkthrough-editor-spotlight>下，右键点击你的集群并选择 **Delete Cluster（删除集群）**。


## 总结

<walkthrough-conclusion-trophy></walkthrough-conclusion-trophy>

恭喜！你已经使用 Cloud Shell 成功部署了 Online Boutique。

<walkthrough-inline-feedback></walkthrough-inline-feedback>

##### 下一步

尝试 Online Boutique 的其他部署方式：
- **Istio/Cloud Service Mesh**：<walkthrough-editor-open-file filePath="./kustomize/components/service-mesh-istio/README.md">参阅这些说明</walkthrough-editor-open-file>。

进一步了解 [Cloud Shell](https://cloud.google.com/shell) IDE 环境与 [Cloud Code](https://cloud.google.com/code) 扩展。
