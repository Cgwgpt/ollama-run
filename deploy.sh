#!/bin/bash
set -e # 如果任何命令失败,立即退出脚本

# --- 配置 ---
# 运行前请根据需要修改这些变量
PROJECT_ID="aidoc-473721"
REGION="asia-southeast1"
SERVICE_NAME="ollama-medgemma"
# Artifact Registry 中的镜像名称
IMAGE_NAME="${REGION}-docker.pkg.dev/${PROJECT_ID}/ollama/${SERVICE_NAME}"
# Dockerfile 的文件名
DOCKERFILE_NAME="Dockerfile_final"

# --- 步骤 1: 启用 Google Cloud 服务 ---
echo "正在启用必要的 Google Cloud 服务..."
gcloud services enable \
    run.googleapis.com \
    artifactregistry.googleapis.com \
    cloudbuild.googleapis.com

# --- 步骤 2: 创建 Artifact Registry 仓库 ---
if ! gcloud artifacts repositories describe ollama --location=${REGION} > /dev/null 2>&1; then
    echo "正在创建 Artifact Registry 仓库 'ollama'..."
    gcloud artifacts repositories create ollama \
        --repository-format=docker \
        --location=${REGION}
else
    echo "Artifact Registry 仓库 'ollama' 已存在。"
fi

# --- 步骤 3: 构建 Docker 镜像 ---
echo "正在使用 Cloud Build 构建 Docker 镜像..."
echo "注意: 此步骤会下载模型,可能需要较长时间。"
gcloud builds submit --tag ${IMAGE_NAME} --file ${DOCKERFILE_NAME}

# --- 步骤 4: 部署到 Cloud Run ---
echo "正在部署服务到 Cloud Run..."
gcloud run deploy ${SERVICE_NAME} \
    --image ${IMAGE_NAME} \
    --region ${REGION} \
    --port 8080 \
    --memory 16Gi \
    --cpu 4 \
    --concurrency 1 \
    --execution-environment gen2 \
    --allow-unauthenticated # 直接允许公共访问

# --- 步骤 5: 显示服务 URL ---
SERVICE_URL=$(gcloud run services describe ${SERVICE_NAME} --region=${REGION} --format='value(status.url)')
echo "----------------------------------------"
echo "部署成功!"
echo "服务 URL: ${SERVICE_URL}"
echo "----------------------------------------"