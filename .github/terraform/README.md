本目录包含本仓库 CI/CD（持续集成与持续交付/持续部署）所用部分基础设施的 Terraform 配置。

## 更新这份 Terraform 配置

如需修改这份 Terraform 配置，请按以下步骤操作：

1. 确保你有权访问 `online-boutique-ci` Google Cloud 项目。
1. 进入本目录：`cd .github/terraform`
1. 设置 PROJECT_ID 环境变量：`export PROJECT_ID=online-boutique-ci`
1. 初始化 Terraform 并下载必要的 Terraform 依赖（例如 "hashicorp/google" Terraform provider）：`terraform init`
1. 应用 Terraform 配置：`terraform apply -var project_id=${PROJECT_ID}`
    * 理想情况下，你会看到输出 `Apply complete! Resources: 0 added, 0 changed, 0 destroyed.`
1. 对 Terraform 代码做出你想要的修改。
1. 再次应用 Terraform 配置：`terraform apply -var project_id=${PROJECT_ID}`
    * 这一次，Terraform 会在应用修改前提示你确认。
