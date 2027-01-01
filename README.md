# LineageOS Device Tree — Samsung Galaxy M13 (SM-M135M / `m13`)

Device tree de Custom ROM para o **Samsung Galaxy M13 (SM-M135M, `m13ub`)**, testada e verificada em hardware real com **LineageOS 23.2 (Android 16)** + **KernelSU-Next (`v3.4.0-legacy`, UAPI 7)** sobre Stock **Binário E (`M135MUBSEEZE2`)**.

## Status em Hardware Real (`SM-M135M`, Binário E `M135MUBSEEZE2`)

| Recurso | Status | Observações |
| --- | --- | --- |
| **Boot / LineageOS 23.2 (Android 16)** | ✅ Funcionando | Kernel `4.19.198` + `sys_close_range` (`#436`) + `sys_epoll_pwait2` (`#441`) |
| **Câmeras (`0.5x`, `1x`, Frontal, Depth)** | ✅ Funcionando | `S5KJN1` 50MP→12.5MP, `GC5035` 5MP UW (`0.5x`), `GC02M1` 2MP Depth, `GC08A3` 8MP Front |
| **Impressão Digital (Goodix `GW3X`)** | ✅ Funcionando | Cadastro 100% + desbloqueio via TA Binário E (`46494e474502`) + patch Metadata v3 |
| **Dados Móveis 4G / RIL / Chamadas** | ✅ Funcionando | `clatd` IPv4 corrigido via backport `sys_close_range` |
| **Wi-Fi / Hotspot / Bluetooth / Áudio** | ✅ Funcionando | SCSC `MX140` (`swlan0` SoftAP + `TetheringConfigOverlayM13`), ABOX + `AUD3004X` + `SMA1303` (microfone corrigido via `mixer_paths.xml` unificado) |
| **Sensores (Proximidade / Acelerômetro / Bússola / Grip)** | ✅ Funcionando | Ear Hover Proximity (`sensors.protos.so` com `prox_lp_scan_mode,1` + `decon_register_notifier` no driver Himax `hx83112f`), `SHUB` + `SX9380` |
| **Desempenho / ZRAM / UI** | ✅ Funcionando | ZRAM 2 GB LZ4 (`init.ramplus.rc`), `powerhint.json`, blur desativado (`supports_background_blur=0`) |
| **Root (KernelSU-Next)** | ✅ Funcionando | `v3.4.0-legacy` (`aff55cb1`, UAPI 7) |

## Hardware Verificado Diretamente da Stock ROM (`M135MUBSEEZE2`)

| Componente | Especificação Verificada |
| --- | --- |
| **Modelo / Codinome** | `SM-M135M` (`m13ub` / `m13`) |
| **SoC** | Samsung Exynos 850 (`s5e3830` / `universal3830`), 8× Cortex-A55 @ 2.0 GHz |
| **GPU** | Mali-G52 MP1 |
| **Kernel** | Linux `4.19.198` (ARM64 `Image`, defconfig `exynos850-m13nsxx_defconfig`) |
| **Tela** | 6.6" PLS LCD, 1080×2408 FHD+ (450 dpi, 60Hz, notch Infinity-V) |
| **Touchscreen** | FocalTech (`ft820x`/`ft8720`), Himax, Ilitek (`ili9881x`) |
| **Câmeras** | 50MP `S5KJN1` + 5MP UW `GC5035` + 2MP Depth `GC02M1` + 8MP Front `GC08A3` |
| **Biometria** | Leitor lateral no botão Power — Goodix `GW3X` (`/dev/goodix_fp`, chip `0x2508a0`) |
| **Áudio** | Exynos ABOX + codec `AUD3004X` + SmartPA Iron Device `SMA1303` |
| **PMIC / Bateria** | `S2MPU12` + `SM5714` Fuelgauge/Charger — 5000 mAh |
| **Armazenamento** | eMMC (`12100000.dwmmc0`), Dynamic Partitions (`super`), F2FS `inlinecrypt` |
| **Wi-Fi / BT** | Samsung SCSC `MX140` |

## Patches Incluídos neste Repositório

### 1. Kernel (`patches/kernel/m13-android16-camera-fp-ksu.patch`)
Patch completo sobre [`physwizz/m135m-T`](https://github.com/physwizz/m135m-T) (commit `f670cb354`) incluindo:
- Backport de `sys_close_range` (`#436`) para 4G/`clatd` IPv4 no Android 16 e `sys_epoll_pwait2` (`#441`) eliminando spam `BLASTBufferQueue errno=38`.
- Correção de kernel panic em `is_get_dual_cal_buf()` (`is-sec-define.c` / `is-device-module-base.c`) quando `rom_dual_cal_data2_start_addr == -1` virava `0xFFFFFFFF`.
- Skip do carregamento bruto V801 EEPROM LSC para sensores traseiros `0, 2, 4` (`is-hw-3aa.c`) e remoção de panics intencionais de QA de câmera (`is-video.c`, `is-debug.c`, `is-groupmgr.c`, `is-device-ischain.c`).
- Compatibilidade TEEGRIS (`drivers/misc/tzdev/core/cred.c`), SELinux Android 16, desativação de DEFEX/PROCA/FIVE e hooks manuais do **KernelSU-Next (`legacy`, commit `aff55cb1`)**.
- Integração do `decon_register_notifier` no driver touch Himax (`hx83xxx_spi`) para acionar `early_suspend`/`late_suspend`/`early_resume`/`late_resume` no blank/unblank do display (habilita `HIMAX_STATE_PROX_LPM` + reguladores compartilhados para despertar a tela pela proximidade e elimina o `ESD - Reset` de 3s ao acordar).

### 2. Vendor Blobs (`patches/vendor/patch_vendor_blobs.py`)
Script Python reproduzível para aplicar sobre o `/vendor` 64-bit (`a21s-common` + firmware/TEE do `SM-M135M` Binário E):
- **`libexynoscamera3.so`**: calibração de sensores e distância focal `1.039mm` da lente ultrawide `0.5x` (`GC5035`).
- **`libbauthserver.so`**:
  - Evita overflow de heap (79 KB escritos em buffer `TEE_Malloc(0xa000)` de 40 KB → `SIGSEGV` em `/lib64/libtzsl.so`) no TA Goodix do Binário E (`00000000-0000-0000-0000-46494e474502` v8.0.0.3) forçando `opCode = 1` em `common_prepare` e zerando `out_data_len` no destrutor `~FPBAuthService`.
  - Libera as 9 validações exclusivas de cabeçalho Metadata v2 (`check_file_size`, `readATemplate`, `readAllTemplates`, etc.) para aceitar templates/calibração **Metadata v3** do Binário E.

## Como Usar

1. Copie `local_manifests/m13.xml` para `.repo/local_manifests/m13.xml` no seu workspace LineageOS e sincronize:
   ```bash
   repo sync -c -j$(nproc --all) --no-clone-bundle --no-tags
   ```
2. Aplique o patch do kernel em `kernel/samsung/m13` (e clone `KernelSU-Next` branch `legacy` em `KernelSU-Next/` com symlink `drivers/kernelsu -> ../KernelSU-Next/kernel`):
   ```bash
   git -C kernel/samsung/m13 apply device/samsung/m13/patches/kernel/m13-android16-camera-fp-ksu.patch
   ```
3. Extraia os blobs proprietários específicos do `SM-M135M` (Binário E `M135MUBSEEZE2`) e aplique os patches nos HALs 64-bit do vendor:
   ```bash
   cd device/samsung/m13
   ./extract-files.py /caminho/para/dump_stock_m135m
   ./patches/vendor/patch_vendor_blobs.py /caminho/para/vendor_extraido
   ```
4. Compile a ROM:
   ```bash
   source build/envsetup.sh
   breakfast m13
   mka bacon
   ```
