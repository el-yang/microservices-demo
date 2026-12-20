## 使用 DeployStack 部署 Online Boutique

下方“在 Google Cloud Shell 中打开”按钮会使用 [DeployStack](https://cloud.google.com/shell/docs/cloud-shell-tutorials/deploystack/overview)，将 Online Boutique 部署到一个新的 Google Kubernetes Engine（GKE）集群中。

<!-- TODO: remove reference to the deploystack-enable branch when it pushes to main -->
<a href="https://ssh.cloud.google.com/cloudshell/editor?cloudshell_git_repo=https%3A%2F%2Fgithub.com%2FGoogleCloudPlatform%2Fmicroservices-demo&shellonly=true&cloudshell_image=gcr.io/ds-artifacts-cloudshell/deploystack_custom_image" target="_new">
    <img alt="在 Cloud Shell 中打开" src="https://gstatic.com/cloudssh/images/open-btn.svg">
</a>

点击该按钮会打开一个 [Cloud Shell](https://cloud.google.com/shell) 会话，你可以在其中选择自己的 Google Cloud 项目。项目选定后，系统会自动执行以下操作：
1. 在所选项目中创建一个 GKE 集群
2. 将 Online Boutique（及其负载生成器）部署到该集群中
