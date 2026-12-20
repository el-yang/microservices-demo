# 基于 RAG 与 AlloyDB 的购物助手

本演示为 Online Boutique 新增了一个名为 `shoppingassistantservice` 的服务。它与由 AlloyDB 支撑的商品目录一起，为前端体验加入了一个具备 RAG（检索增强生成）能力的 AI 助手，帮助用户推荐符合其家居装饰风格的商品。

## 搭建说明

**注意：** 本演示要求你拥有 Google Cloud 项目的 `owner` 角色，否则可能无法启用 API 或修改本演示所需的 VPC 规则。

1. 设置一些环境变量。
    ```sh
    export PROJECT_ID=<project_id>
    export PROJECT_NUMBER=<project_number>
    export PGPASSWORD=<pgpassword>
    ```

    **注意**：Google Cloud 项目的项目 ID 与项目编号可在控制台中查到。PostgreSQL 密码可自行设定，但请务必记下来。

1. 切换默认的 Google Cloud 项目。
    ```sh
    gcloud auth login
    gcloud config set project $PROJECT_ID
    ```

1. 启用 Google Kubernetes Engine（GKE）和 Artifact Registry（AR）API。
    ```sh
    gcloud services enable container.googleapis.com
    gcloud services enable artifactregistry.googleapis.com
    ```

1. 创建一个 GKE Autopilot 集群。这可能需要几分钟。
    ```sh
    gcloud container clusters create-auto cymbal-shops \
        --region=us-central1 \
        --labels dev-tutorial=online-boutique
    ```

1. 将 Kubernetes 上下文切换到你刚创建的 GKE 集群。
    ```sh
    gcloud container clusters get-credentials cymbal-shops \
        --region us-central1
    ```

1. 创建一个 Artifact Registry 容器镜像仓库。
    ```sh
    gcloud artifacts repositories create images \
        --repository-format=docker \
        --location=us-central1
    ```

1. 在本地克隆 `microservices-demo` 仓库。
    ```sh
    git clone https://github.com/GoogleCloudPlatform/microservices-demo \
        && cd microservices-demo/
    ```

1. 运行脚本 #1。如果询问策略绑定（policy bindings），请选择 `None`。这可能需要几分钟。
    ```sh
    ./kustomize/components/shopping-assistant/scripts/1_deploy_alloydb_infra.sh
    ```

    **注意**：如果你使用的是 macOS 且 `sed` 不是 GNU 版本，可能需要把脚本中的 `sed` 改为 `gsed`。

1. 在 Compute Engine（GCE）中创建一台 Linux 虚拟机。
    ```sh
    gcloud compute instances create gce-linux \
        --zone=us-central1-a \
        --machine-type=e2-micro \
        --image-family=debian-12 \
        --image-project=debian-cloud 
    ```

1. SSH 登录该虚拟机。从这里直到退出之前，所有步骤都在虚拟机内完成。
    ```sh
    gcloud compute ssh gce-linux \
        --zone "us-central1-a"
    ```

1. 安装 Postgres 客户端并设置默认的 Google Cloud 项目。
    ```sh
    sudo apt-get install -y postgresql-client
    gcloud auth login
    gcloud config set project <PROJECT_ID>
    ```

1. 把脚本 #2、Python 脚本和 products.json 复制到虚拟机，并确保脚本具有可执行权限。
    ```sh
    nano 2_create_populate_alloydb_tables.sh # 粘贴内容
    nano generate_sql_from_products.py # 粘贴内容
    nano products.json # 粘贴内容
    chmod +x 2_create_populate_alloydb_tables.sh
    chmod +x generate_sql_from_products.py
    ```

    **注意：** 这些文件位于：
    - `kustomize/components/shopping-assistant/scripts/2_create_populate_alloydb_tables.sh`
    - `kustomize/components/shopping-assistant/scripts/generate_sql_from_products.py`
    - `src/productcatalogservice/products.json`

1. 在虚拟机中运行脚本 #2。如果提示输入 postgres 密码，应与之前脚本 #1 中设置的一致。这可能需要几分钟。
    ```sh
    ./2_create_populate_alloydb_tables.sh
    ```

1. 退出 SSH。
    ```sh
    exit
    ```

1. 在[凭据页面](https://pantheon.corp.google.com/apis/credentials)创建一个拥有“Generative Language API”权限的 API 密钥，并记下该密钥。

1. 替换 shoppingassistant 服务中的 Google API 密钥占位符。
    ```sh
    export GOOGLE_API_KEY=<google_api_key>
    sed -i "s/GOOGLE_API_KEY_VAL/${GOOGLE_API_KEY}/g" kustomize/components/shopping-assistant/shoppingassistantservice.yaml
    ```

1. 编辑根 Kustomize 文件以启用 `alloydb` 和 `shopping-assistant` 组件。
    ```sh
    nano kubernetes-manifests/kustomization.yaml # 按下文进行修改
    ```
    
    ```yaml
    # ...文件开头
    components: # 取消本行注释
    # - ../kustomize/components/cymbal-branding
    # - ../kustomize/components/google-cloud-operations
    # - ../kustomize/components/memorystore
    # - ../kustomize/components/network-policies
     - ../kustomize/components/alloydb # 取消本行注释
     - ../kustomize/components/shopping-assistant # 取消本行注释
    # - ../kustomize/components/spanner
    # - ../kustomize/components/container-images-tag
    # - ../kustomize/components/container-images-tag-suffix
    # - ../kustomize/components/container-images-registry
    ```

1. 部署到 GKE 集群。
    ```sh
    skaffold run --default-repo=us-central1-docker.pkg.dev/$PROJECT_ID/images
    ```

1. 等待所有 Pod 启动并运行，然后找到外部 IP 并访问它。
    ```sh
    kubectl get pods
    kubectl get services
    ```
