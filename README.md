# LineageOS Device Tree — Samsung Galaxy M13 (SM-M135M / `m13`)

Device tree de Custom ROM para o **Samsung Galaxy M13 (SM-M135M, `m13ub`)**, baseada na árvore comum **Exynos 850 Linux 4.19** (`device/samsung/a21s-common` / LineageOS `lineage-23.2`, facilmente adaptável para LineageOS 21/22/23/24 ou ROMs baseadas como crDroid, EvolutionX, PixelOS).

## Hardware Verificado Diretamente da Stock ROM (`M135MUBS4CWK1`)

| Componente | Especificação Verificada |
| --- | --- |
| **Modelo / Codinome** | `SM-M135M` (`m13ub` / `m13`) |
| **SoC** | Samsung Exynos 850 (`s5e3830` / `universal3830`), 8× Cortex-A55 @ 2.0 GHz |
| **GPU** | Mali-G52 MP1 |
| **Kernel** | Linux `4.19.198` (ARM64 `Image`, defconfig `exynos850-m13nsxx_defconfig`) |
| **Tela** | 6.6" PLS LCD, 1080×2408 FHD+ (450 dpi, 60Hz, notch Infinity-V) |
| **Touchscreen** | FocalTech (`ft820x`/`ft8720`), Himax, Ilitek (`ili9881x`) |
| **Câmeras** | 50MP `S5KJN1` + 5MP UW `GC5035` + 2MP Depth `GC02M1` + 8MP Front `GC08A3` |
| **Biometria** | Leitor lateral no botão Power — Goodix `GW3X` (`/dev/goodix_fp`) |
| **Áudio** | Exynos ABOX + codec `AUD3004X` + SmartPA Iron Device `SMA1303` |
| **PMIC / Bateria** | `S2MPU12` + `SM5714` Fuelgauge/Charger — 5000 mAh |
| **Armazenamento** | eMMC (`12100000.dwmmc0`), Dynamic Partitions (`super`), F2FS `inlinecrypt` |
| **Wi-Fi / BT** | Samsung SCSC `MX140` |

## Como Usar

1. Copie `local_manifests/m13.xml` para `.repo/local_manifests/m13.xml` no seu workspace LineageOS e sincronize:
   ```bash
   repo sync -c -j$(nproc --all) --no-clone-bundle --no-tags
   ```
2. Copie esta pasta para `device/samsung/m13`:
   ```bash
   cp -r android_device_samsung_m13 device/samsung/m13
   ```
3. Extraia os blobs proprietários específicos do SM-M135M a partir de uma Stock ROM desempacotada (ou aparelho com ADB root):
   ```bash
   cd device/samsung/m13
   ./extract-files.py /caminho/para/dump_stock_m135m
   ```
4. Compile a ROM:
   ```bash
   source build/envsetup.sh
   breakfast m13
   mka bacon
   ```
