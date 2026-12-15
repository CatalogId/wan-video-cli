#!/usr/bin/env bash
set -euo pipefail

SD_CLI="./stable-diffusion.cpp/build/bin/sd-cli"
IMG_MODEL=""
PROMPT="a simple red cube rotating slightly, clean lighting"
NEG_PROMPT="blurry, distorted, low quality, text, watermark"
PROMPTS_FILE=""
FRAMES=6
WIDTH=256
HEIGHT=256
STEPS=15
CFG_SCALE=7.0
SAMPLER="euler"
SEED=42
FPS=6
THREADS=2
SLEEP_SEC=2
OUT_NAME="stopmotion_$(date +%Y%m%d_%H%M%S)"

usage() {
  cat <<'EOF'
Usage: ./stopmotion.sh --model path/to/model.gguf [options]

Opsi utama:
  --model PATH        Path model gambar (wajib, mis. models/sd15-q8_0.gguf)
  -p, --prompt TEXT   Prompt dasar jika tidak memakai --prompts-file
  --prompts-file FILE File teks berisi 1 prompt per frame (mengoverride --prompt & -f)
  -f, --frames N      Jumlah keyframe jika memakai --prompt tunggal (default: 6)
  -W, --width N       Lebar gambar (default: 256)
  -H, --height N      Tinggi gambar (default: 256)
  -s, --steps N       Jumlah sampling steps per frame (default: 15)
  --fps N             FPS output video stop-motion (default: 6)
  --threads N         Jumlah thread CPU per render frame (default: 2)
  --sleep N           Jeda detik antar-frame agar suhu CPU turun (default: 2)
  -o, --output NAME   Nama file output di outputs/<NAME>.mp4
