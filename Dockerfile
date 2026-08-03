# clean base image containing only comfyui, comfy-cli and comfyui-manager
FROM runpod/worker-comfyui:5.8.4-base
#
# build-time tokens for gated downloads — never baked into final image.
# pass via: docker build --build-arg HF_TOKEN=$HF_TOKEN ...
ARG HF_TOKEN=""

# install custom nodes into comfyui
RUN git clone https://github.com/scraed/LanPaint /comfyui/custom_nodes/LanPaint
RUN git clone https://github.com/goodguy1963/ComfyUI-ThinkingLLM.git /comfyui/custom_nodes/comfyui-thinkingllm
RUN git clone https://github.com/john-mnz/ComfyUI-Inspyrenet-Rembg.git /comfyui/custom_nodes/ComfyUI-Inspyrenet-Rembg
RUN pip install --no-cache-dir -r /comfyui/custom_nodes/ComfyUI-Inspyrenet-Rembg/requirements.txt
RUN git clone https://github.com/wama-rohan/comfyui-category-template-picker.git /comfyui/custom_nodes/comfyui-category-template-picker

# Upgrade transformers library so that it knows how to read gemma4 architectures
RUN pip install --no-cache-dir --upgrade transformers accelerate

# =====================================================================
# DOWNLOAD VIA HUGGING FACE BUCKET (PUBLIC)
# =====================================================================
# 1. Install the Hugging Face CLI tool inside the image layer
RUN curl -LsSf https://hf.co/cli/install.sh | bash

# 2. Add both common fallback execution bins directly to the system environment path
ENV PATH="/root/.local/bin:/usr/local/bin:${PATH}"

# 3. Download Qwen-VL model weights from HF Bucket
RUN mkdir -p /comfyui/models/LLM/Qwen-VL/gemma-4-E2B-it && \
    hf buckets sync hf://buckets/wamarohan/gemma-4-E2B-it-bucket /comfyui/models/LLM/Qwen-VL/gemma-4-E2B-it

RUN mkdir -p /comfyui/templates/Photoshoot_templates && \
    hf buckets sync hf://buckets/wamarohan/photoshoot-templates /comfyui/templates/Photoshoot_templates
RUN find /comfyui/templates/Photoshoot_templates -maxdepth 2 | sort

# 4. Sync Text Encoders, VAE, and Diffusion Models from HF Buckets
RUN mkdir -p /comfyui/models/text_encoders && \
    hf buckets sync hf://buckets/wamarohan/models-bucket/text_encoders /comfyui/models/text_encoders

RUN mkdir -p /comfyui/models/vae && \
    hf buckets sync hf://buckets/wamarohan/models-bucket/vae /comfyui/models/vae

RUN mkdir -p /comfyui/models/diffusion_models && \
    hf buckets sync hf://buckets/wamarohan/models-bucket/diffusion_models /comfyui/models/diffusion_models


ENV PYTHONUNBUFFERED=1
