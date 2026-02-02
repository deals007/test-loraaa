FROM nvidia/cuda:12.1.1-runtime-ubuntu22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV PIP_DISABLE_PIP_VERSION_CHECK=1
ENV PYTHONUNBUFFERED=1

# System deps
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 python3-pip python3-venv \
    git curl unzip ca-certificates \
    libgl1 libglib2.0-0 \
 && rm -rf /var/lib/apt/lists/*

# Workspace
WORKDIR /workspace

# Get ComfyUI
RUN git clone https://github.com/comfyanonymous/ComfyUI.git /workspace/ComfyUI

# Python deps
RUN python3 -m pip install --upgrade pip wheel setuptools \
 && pip install --no-cache-dir torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121 \
 && pip install --no-cache-dir -r /workspace/ComfyUI/requirements.txt \
 && pip install --no-cache-dir safetensors huggingface_hub

# Copy startup script
COPY start.sh /start.sh
RUN chmod +x /start.sh

# Koyeb uses $PORT
ENV PORT=8000
EXPOSE 8000

CMD ["/start.sh"]
