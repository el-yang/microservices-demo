<!-- Copyright 2022 Google LLC

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License. -->

# 使用 Terraform 在 GKE 集群上部署 Online Boutique

本页将带你完成使用 Terraform 在 [Google Kubernetes Engine（GKE）](https://cloud.google.com/kubernetes-engine) 集群上部署 [Online Boutique](https://github.com/GoogleCloudPlatform/microservices-demo) 示例应用所需的步骤。

## 前置条件

1. 在 Google Cloud 上[创建一个新项目或使用已有项目](https://cloud.google.com/resource-manager/docs/creating-managing-projects#console)，并确保该项目[已启用结算功能](https://cloud.google.com/billing/docs/how-to/verify-billing-enabled)。

## 部署示例应用

1. 克隆 GitHub 仓库。

    ```bash
    git clone https://github.com/GoogleCloudPlatform/microservices-demo.git
    ```

1. 进入包含 Terraform 安装脚本的 `terraform/` 目录。

    ```bash
    cd microservices-demo/terraform
    ```

1. 打开 `terraform.tfvars` 文件，将 `gcp_project_id` 变量中的 `<project_id_here>` 替换为 [GCP 项目 ID](https://cloud.google.com/resource-manager/docs/creating-managing-projects?hl=en#identifying_projects)。

1. （可选）如果你想预置一个 [Google Cloud Memorystore（Redis）](https://cloud.google.com/memorystore) 实例，可以在此 `terraform.tfvars` 文件中把 `memorystore = false` 改为 `memorystore = true`。

1. 初始化 Terraform。

    ```bash
    terraform init
    ```

1. 查看将会创建哪些资源。

    ```bash
    terraform plan
    ```

1. 创建资源并部署示例应用。

    ```bash
    terraform apply
    ```

    1. 如果出现确认提示，输入 `yes` 并按回车键。

    注意：该步骤大约需要 10 分钟，请不要中断进程。

Terraform 脚本执行完成后，你可以查找 frontend 的外部 IP 地址来访问示例应用。

- 方式 1：

    ```bash
    kubectl get service frontend-external | awk '{print $4}'
    ```

- 方式 2：在 Google Cloud 控制台中进入 “Kubernetes Engine”，再进入 “Services & Ingress”（服务与 Ingress），找到与 “frontend-external” 关联的 Endpoint（端点）。

## 清理

为了避免 Google Cloud 账户因本示例应用使用的资源而产生费用，你可以删除包含这些资源的项目，或者保留项目并逐个删除资源。

在不删除项目的情况下，移除 Terraform 创建的各个资源：

1. 进入 `terraform/` 目录。

1. 将 `google_container_cluster` 资源（GKE 集群）的 `deletion_protection`（删除保护）设置为 `false`。

   ```bash
   # 取消注释这一行："deletion_protection = false"
   sed -i "s/# deletion_protection/deletion_protection/g" main.tf

   # 重新应用 Terraform 以更新状态
   terraform apply
   ```

1. 运行以下命令：

   ```bash
   terraform destroy
   ```

   1. 如果出现确认提示，输入 `yes` 并按回车键。
