#!/bin/bash
set -e

echo "🚀 Deploying TikTok Downloader with GPU Support..."

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker first."
    exit 1
fi

# Check if nvidia-docker is available
if ! command -v nvidia-docker &> /dev/null; then
    echo "⚠️  nvidia-docker not found. Installing nvidia-docker2..."
    # Install nvidia-docker2
    distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
    curl -s -L https://nvidia.github.io/nvidia-docker/gpgkey | sudo apt-key add -
    curl -s -L https://nvidia.github.io/nvidia-docker/$distribution/nvidia-docker.list | sudo tee /etc/apt/sources.list.d/nvidia-docker.list
    sudo apt-get update && sudo apt-get install -y nvidia-docker2
    sudo systemctl restart docker
fi

# Stop existing container if running
echo "🛑 Stopping existing container..."
docker stop tiktok-downloader 2>/dev/null || true
docker rm tiktok-downloader 2>/dev/null || true

# Build the image
echo "🔨 Building Docker image..."
docker build --no-cache -t tiktok-downloader .

# Run the container with GPU support
echo "🚀 Starting container with GPU support..."
docker run -d \
    --name tiktok-downloader \
    --gpus all \
    -p 5000:5000 \
    -v $(pwd)/downloads:/app/downloads \
    -v $(pwd)/templates:/app/templates \
    -v $(pwd)/instagram_cookies.txt:/app/instagram_cookies.txt \
    --restart unless-stopped \
    tiktok-downloader

echo "✅ TikTok Downloader deployed successfully!"
echo "🌐 Access the app at: http://localhost:5000"
echo "📊 Check logs with: docker logs tiktok-downloader"
echo "🛑 Stop with: docker stop tiktok-downloader" 