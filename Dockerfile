# 使用官方的 Ollama 镜像作为基础
FROM ollama/ollama:latest

# 设置 Ollama 监听的地址和端口,8080 与 Cloud Run 部署命令一致
ENV OLLAMA_HOST 0.0.0.0:8080

# 定义模型存储的目录
ENV OLLAMA_MODELS /models

# 在构建镜像时就下载并打包模型
# 您可以将下面的模型替换为任何想用的 Hugging Face GGUF 模型
ENV MODEL hf.co/unsloth/medgemma-4b-it-GGUF:Q4_K_M
RUN ollama serve & sleep 5 && ollama pull $MODEL

# 容器启动时运行 Ollama 服务
ENTRYPOINT ["ollama", "serve"]
