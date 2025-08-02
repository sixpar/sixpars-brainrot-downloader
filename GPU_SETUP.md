# GPU Setup Guide for TikTok Downloader

## Prerequisites

### 1. NVIDIA Drivers
Make sure you have the latest NVIDIA drivers installed:
```bash
# Check if NVIDIA drivers are installed
nvidia-smi

# If not installed, install them:
sudo apt update
sudo apt install nvidia-driver-535  # or latest version
sudo reboot
```

### 2. Docker with GPU Support
Install nvidia-docker2:
```bash
# Add NVIDIA repository
distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
curl -s -L https://nvidia.github.io/nvidia-docker/gpgkey | sudo apt-key add -
curl -s -L https://nvidia.github.io/nvidia-docker/$distribution/nvidia-docker.list | sudo tee /etc/apt/sources.list.d/nvidia-docker.list

# Install nvidia-docker2
sudo apt-get update
sudo apt-get install -y nvidia-docker2

# Restart Docker
sudo systemctl restart docker
```

### 3. Verify GPU Support
Test if Docker can access your GPU:
```bash
# This should show your GPU info
docker run --rm --gpus all nvidia/cuda:11.8-base-ubuntu20.04 nvidia-smi
```

## Deployment

### Option 1: Using the Deploy Script (Recommended)
```bash
cd tiktok-downloader
chmod +x deploy.sh
./deploy.sh
```

### Option 2: Manual Docker Compose
```bash
cd tiktok-downloader
docker compose up -d --build
```

### Option 3: Manual Docker Run
```bash
cd tiktok-downloader
docker build -t tiktok-downloader .
docker run -d \
    --name tiktok-downloader \
    --gpus all \
    -p 5000:5000 \
    -v $(pwd)/downloads:/app/downloads \
    -v $(pwd)/templates:/app/templates \
    -v $(pwd)/instagram_cookies.txt:/app/instagram_cookies.txt \
    --restart unless-stopped \
    tiktok-downloader
```

## Troubleshooting

### Common Issues

#### 1. "nvidia-docker: command not found"
```bash
# Install nvidia-docker2
sudo apt-get install -y nvidia-docker2
sudo systemctl restart docker
```

#### 2. "docker: Error response from daemon: could not select device driver"
```bash
# Make sure nvidia-docker2 is properly installed
sudo systemctl restart docker
docker run --rm --gpus all nvidia/cuda:11.8-base-ubuntu20.04 nvidia-smi
```

#### 3. "No such file or directory: nvidia-smi"
The container doesn't have NVIDIA runtime access. Check:
- nvidia-docker2 installation
- Docker daemon configuration
- GPU driver installation

#### 4. "Permission denied" errors
```bash
# Add your user to the docker group
sudo usermod -aG docker $USER
# Log out and back in, or run:
newgrp docker
```

#### 5. Container fails to start
Check logs:
```bash
docker logs tiktok-downloader
```

### Verification Commands

```bash
# Check if GPU is accessible from Docker
docker run --rm --gpus all nvidia/cuda:11.8-base-ubuntu20.04 nvidia-smi

# Check container logs
docker logs tiktok-downloader

# Check if container is running
docker ps

# Check GPU usage
nvidia-smi
```

## Performance Benefits

With GPU support, the TikTok downloader can:
- Use hardware-accelerated video encoding (NVENC)
- Process videos faster with GPU-accelerated HandBrake
- Handle multiple concurrent downloads more efficiently

## Support

If you're still having issues:
1. Check the logs: `docker logs tiktok-downloader`
2. Verify GPU setup: `nvidia-smi`
3. Test Docker GPU access: `docker run --rm --gpus all nvidia/cuda:11.8-base-ubuntu20.04 nvidia-smi`
4. Make sure you're using the latest NVIDIA drivers 