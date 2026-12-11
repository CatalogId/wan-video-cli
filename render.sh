#!/usr/bin/env bash
set -euo pipefail

SD_CLI="./stable-diffusion.cpp/build/bin/sd-cli"
T5_MODEL="models/umt5-xxl-encoder-Q3_K_S.gguf"
VAE_MODEL="models/wan_2.1_vae.safetensors"
DIFFUSION_MODEL="models/wan2.1-vace-1.3b-q3_k_m.gguf"

PROMPT="a cinematic shot of a cat walking on a rainy neon street, high quality"
NEG_PROMPT="blurry, static, distorted, low quality, deformed"
WIDTH=480; HEIGHT=320; FRAMES=17; STEPS=10; CFG_SCALE=5.0; SAMPLER="euler"; SEED=-1
OUT_NAME="video_$(date +%Y%m%d_%H%M%S)"

usage() {
  echo "Usage: ./render.sh [-p prompt] [-m vace|t2v|path] [-W width] [-H height] [-f frames] [-s steps] [-c cfg] [--seed N] [-o name]"
}
while [[ $# -gt 0 ]]; do
  case "$1" in
    -p|--prompt) PROMPT="$2"; shift 2 ;;
    -n|--neg) NEG_PROMPT="$2"; shift 2 ;;
    -m|--model)
      case "$2" in
        vace) DIFFUSION_MODEL="models/wan2.1-vace-1.3b-q3_k_m.gguf" ;;
        t2v)  DIFFUSION_MODEL="models/wan2.1_t2v_1.3b-q4_k_m.gguf" ;;
        *)    DIFFUSION_MODEL="$2" ;;
      esac; shift 2 ;;
    -W|--width) WIDTH="$2"; shift 2 ;;
    -H|--height) HEIGHT="$2"; shift 2 ;;
    -f|--frames) FRAMES="$2"; shift 2 ;;
    -s|--steps) STEPS="$2"; shift 2 ;;
    -c|--cfg) CFG_SCALE="$2"; shift 2 ;;
    --seed) SEED="$2"; shift 2 ;;
    -o|--output) OUT_NAME="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "Error: Opsi tidak dikenal '$1'" >&2; exit 1 ;;
    *) PROMPT="$1"; shift ;;
  esac
done
[[ -x "$SD_CLI" ]] || { echo "Error: $SD_CLI tidak ditemukan" >&2; exit 1; }
command -v ffmpeg >/dev/null || { echo "Error: ffmpeg belum terpasang" >&2; exit 1; }
for f in "$DIFFUSION_MODEL" "$T5_MODEL" "$VAE_MODEL"; do
  [[ -f "$f" ]] || { echo "Error: Model tidak ditemukan: $f" >&2; exit 1; }
done

mkdir -p outputs
AVI_PATH="outputs/${OUT_NAME}.avi"
MP4_PATH="outputs/${OUT_NAME}.mp4"

"$SD_CLI" -M vid_gen --diffusion-model "$DIFFUSION_MODEL" --t5xxl "$T5_MODEL" --vae "$VAE_MODEL" \
  -p "$PROMPT" -n "$NEG_PROMPT" -W "$WIDTH" -H "$HEIGHT" --video-frames "$FRAMES" \
  --steps "$STEPS" --cfg-scale "$CFG_SCALE" --sampling-method "$SAMPLER" --seed "$SEED" \
  --threads "$(nproc)" -o "$AVI_PATH"

ffmpeg -y -i "$AVI_PATH" -c:v libx264 -crf 23 -pix_fmt yuv420p "$MP4_PATH"
rm -f "$AVI_PATH"
echo "Video selesai! File tersimpan di: $MP4_PATH"
