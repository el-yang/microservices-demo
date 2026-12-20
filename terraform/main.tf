# Copyright 2022 Google LLC
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# 局部变量定义
locals {
  base_apis = [
    "container.googleapis.com",
    "monitoring.googleapis.com",
    "cloudtrace.googleapis.com",
    "cloudprofiler.googleapis.com"
  ]
  memorystore_apis = ["redis.googleapis.com"]
  cluster_name     = google_container_cluster.my_cluster.name
}

# 启用 Google Cloud API
module "enable_google_apis" {
  source  = "terraform-google-modules/project-factory/google//modules/project_services"
  version = "~> 18.0"

  project_id                  = var.gcp_project_id
  disable_services_on_destroy = false

  # activate_apis 是基础 API 集合（base_apis）与用户所选部署选项所需 API 的并集
  activate_apis = concat(local.base_apis, var.memorystore ? local.memorystore_apis : [])
}

# 创建 GKE 集群
resource "google_container_cluster" "my_cluster" {

  name     = var.name
  location = var.region

  # 为该集群启用 Autopilot
  enable_autopilot = true

  # 设置空的 ip_allocation_policy，使 Autopilot 集群能够正确启动
  ip_allocation_policy {
  }

  # 在你准备好（并确定要）销毁集群之前，
  # 请不要将 deletion_protection 设为 false。
  # deletion_protection = false

  depends_on = [
    module.enable_google_apis
  ]
}

# 获取集群的访问凭据
module "gcloud" {
  source  = "terraform-google-modules/gcloud/google"
  version = "~> 4.0"

  platform              = "linux"
  additional_components = ["kubectl", "beta"]

  create_cmd_entrypoint = "gcloud"
  # 该模块不支持显式依赖声明，
  # 因此通过局部变量来施加隐式依赖
  create_cmd_body = "container clusters get-credentials ${local.cluster_name} --zone=${var.region} --project=${var.gcp_project_id}"
}

# 应用 YAML 格式的 kubernetes-manifest 配置
resource "null_resource" "apply_deployment" {
  provisioner "local-exec" {
    interpreter = ["bash", "-exc"]
    command     = "kubectl apply -k ${var.filepath_manifest} -n ${var.namespace}"
  }

  depends_on = [
    module.gcloud
  ]
}

# 结束前等待所有 Pod 进入就绪状态
resource "null_resource" "wait_conditions" {
  provisioner "local-exec" {
    interpreter = ["bash", "-exc"]
    command     = <<-EOT
    kubectl wait --for=condition=AVAILABLE apiservice/v1beta1.metrics.k8s.io --timeout=180s
    kubectl wait --for=condition=ready pods --all -n ${var.namespace} --timeout=280s
    EOT
  }

  depends_on = [
    resource.null_resource.apply_deployment
  ]
}
