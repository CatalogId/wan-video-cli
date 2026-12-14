# wan-video-cli

CLI Video Generator menggunakan `stable-diffusion.cpp` dengan dukungan model `Wan2.1` (`VACE-1.3B` / `T2V-1.3B`) dan `Wan2.2` (`TI2V-5B` / `A14B`).

## Prasyarat
1. Binary `./stable-diffusion.cpp/build/bin/sd-cli` sudah di-build (versi yang mendukung Wan 2.1 & Wan 2.2).
2. `ffmpeg` terpasang di sistem.
3. Siapkan file model di folder `models/` sesuai mode yang digunakan:
   - **Umum (wajib):** `umt5-xxl-encoder-Q3_K_S.gguf`
   - **Wan 2.1 (`vace` / `t2v`):**
     - `wan2.1-vace-1.3b-q3_k_m.gguf` *(default)* atau `wan2.1_t2v_1.3b-q4_k_m.gguf`
     - `wan_2.1_vae.safetensors`
   - **Wan 2.2 TI2V-5B (`ti2v5b`):**
     - `wan2.2-ti2v-5b-q4_k_m.gguf`
     - `wan_2.2_vae.safetensors`
   - **Wan 2.2 A14B (`a14b`):**
     - `wan2.2-t2v-a14b-lownoise-q4_k_m.gguf`
     - `wan2.2-t2v-a14b-highnoise-q4_k_m.gguf`
     - `wan_2.1_vae.safetensors`

## Penggunaan

Text-to-Video (Wan 2.1 default):

    ./render.sh -p "a cyberpunk drone flying over jakarta at night" -m t2v -W 480 -H 320 -f 17 -s 10

Text/Image-to-Video (Wan 2.2 TI2V-5B):

    ./render.sh -p "a cyberpunk drone flying over jakarta at night" -m ti2v5b -i input.png -W 480 -H 320 -f 17 -s 10

Text-to-Video MoE (Wan 2.2 A14B):

    ./render.sh -p "a cyberpunk drone flying over jakarta at night" -m a14b -W 480 -H 320 -f 17 -s 10

Lihat semua opsi:

    ./render.sh --help