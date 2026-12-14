#!/usr/bin/env bash
set -euo pipefail

SD_CLI="./stable-diffusion.cpp/build/bin/sd-cli"
T5_MODEL="models/umt5-xxl-encoder-Q3_K_S.gguf"

# Default ke Wan 2.1 VACE
MODEL_KEY="vace"
DIFFUSION_MODEL="models/wan2.1-vace-1.3b-q3_k_m.gguf"
HIGH_NOISE_MODEL=""
VAE_MODEL="models/wan_2.1_vae.safetensors"
INIT_IMG=""

PROMPT="a cinematic shot of a cat walking on a rainy neon street, high quality"
NEG_PROMPT="blurry, static, distorted, low quality, deformed"
WIDTH=480; HEIGHT=320; FRAMES=17; STEPS=10; CFG_SCALE=5.0; SAMPLER="euler"; SEED=-1
OUT_NAME="video_$(date +%Y%m%d_%H%M%S)"

usage() {
  cat <<'EOF'
Usage: ./render.sh [-p prompt] [-m vace|t2v|ti2v5b|a14b|path] [-i init_img] [--high-noise path] [--vae path] [-W width] [-H height] [-f frames] [-s steps] [-c cfg] [--seed N] [-o name]

Preset model (-m):
  vace    Wan 2.1 VACE 1.3B (default) + wan_2.1_vae.safetensors
  t2v     Wan 2.1 T2V 1.3B  + wan_2.1_vae.safetensors
  ti2v5b  Wan 2.2 TI2V 5B     + wan_2.2_vae.safetensors (mendukung -i/--init-img)
  a14b    Wan 2.2 A14B MoE    + wan_2.1_vae.safetensors (memerlukan model low-noise & high-noise)
  <path>  Path langsung ke file .gguf model difusi kustom
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -p|--prompt) PROMPT="$2"; shift 2 ;;
    -n|--neg) NEG_PROMPT="$2"; shift 2 ;;
    -m|--model)
      MODEL_KEY="$2"
      case "$2" in
        vace)
          DIFFUSION_MODEL="models/wan2.1-vace-1.3b-q3_k_m.gguf"
          VAE_MODEL="models/wan_2.1_vae.safetensors"
          HIGH_NOISE_MODEL=""
          ;;
        t2v)
          DIFFUSION_MODEL="models/wan2.1_t2v_1.3b-q4_k_m.gguf"
          VAE_MODEL="models/wan_2.1_vae.safetensors"
          HIGH_NOISE_MODEL=""
          ;;
        ti2v5b)
          DIFFUSION_MODEL="models/wan2.2-ti2v-5b-q4_k_m.gguf"
          VAE_MODEL="models/wan_2.2_vae.safetensors"
          HIGH_NOISE_MODEL=""
          ;;
        a14b)
          DIFFUSION_MODEL="models/wan2.2-t2v-a14b-lownoise-q4_k_m.gguf"
          HIGH_NOISE_MODEL="models/wan2.2-t2v-a14b-highnoise-q4_k_m.gguf"
          VAE_MODEL="models/wan_2.1_vae.safetensors"
          ;;
        *)
          DIFFUSION_MODEL="$2"
          ;;
      esac
      shift 2
      ;;
    -i|--init-img) INIT_IMG="$2"; shift 2 ;;
    --high-noise) HIGH_NOISE_MODEL="$2"; shift 2 ;;
    --vae) VAE_MODEL="$2"; shift 2 ;;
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

REQUIRED_FILES=("$DIFFUSION_MODEL" "$T5_MODEL" "$VAE_MODEL")
if [[ -n "$HIGH_NOISE_MODEL" ]]; then
  REQUIRED_FILES+=("$HIGH_NOISE_MODEL")
fi

for f in "${REQUIRED_FILES[@]}"; do
  [[ -f "$f" ]] || { echo "Error: Model tidak ditemukan: $f" >&2; exit 1; }
done

if [[ -n "$INIT_IMG" && ! -f "$INIT_IMG" ]]; then
  echo "Error: Gambar awal (--init-img) tidak ditemukan: $INIT_IMG" >&2
  exit 1
fi

mkdir -p outputs
AVI_PATH="outputs/${OUT_NAME}.avi"
MP4_PATH="outputs/${OUT_NAME}.mp4"

CMD=(
  "$SD_CLI" -M vid_gen
  --diffusion-model "$DIFFUSION_MODEL"
  --t5xxl "$T5_MODEL"
  --vae "$VAE_MODEL"
  -p "$PROMPT"
  -n "$NEG_PROMPT"
  -W "$WIDTH"
  -H "$HEIGHT"
  --video-frames "$FRAMES"
  --steps "$STEPS"
  --cfg-scale "$CFG_SCALE"
  --sampling-method "$SAMPLER"
  --seed "$SEED"
  --threads "$(nproc)"
  -o "$AVI_PATH"
)

if [[ -n "$HIGH_NOISE_MODEL" ]]; then
  CMD+=(--high-noise-diffusion-model "$HIGH_NOISE_MODEL")
fi

if [[ -n "$INIT_IMG" ]]; then
  CMD+=(--init-img "$INIT_IMG")
fi

"${CMD[@]}"

ffmpeg -y -i "$AVI_PATH" -c:v libx264 -crf 23 -pix_fmt yuv420p "$MP4_PATH"
rm -f "$AVI_PATH"
echo "Video selesai! File tersimpan di: $MP4_PATH"