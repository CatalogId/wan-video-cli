# wan-video-cli

CLI Video Generator menggunakan `stable-diffusion.cpp` dan model `Wan2.1` (`Wan2.1-VACE-1.3B` / `Wan2.1-T2V-1.3B`).

## Prasyarat
1. Binary `./stable-diffusion.cpp/build/bin/sd-cli` sudah di-build.
2. `ffmpeg` terpasang di sistem.
3. Model berada di folder `models/`:
   - `wan2.1-vace-1.3b-q3_k_m.gguf` *(default)* atau `wan2.1_t2v_1.3b-q4_k_m.gguf`
   - `umt5-xxl-encoder-Q3_K_S.gguf`
   - `wan_2.1_vae.safetensors`

## Penggunaan

    ./render.sh -p "a cyberpunk drone flying over jakarta at night" -m t2v -W 480 -H 320 -f 17 -s 10

Lihat semua opsi:

    ./render.sh --help
