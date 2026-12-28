#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#
# Device Tree for Samsung Galaxy M13 (SM-M135M / m13ub)
# Based on Exynos 850 (s5e3830 / universal3830) Linux 4.19 common tree
# Stock ROM Reference: m13ub-user 13 TP1A.220624.014 M135MUBS4CWK1 release-keys
#

DEVICE_PATH := device/samsung/m13

# Inherit from the Exynos 850 (Linux 4.19) common tree
include device/samsung/a21s-common/BoardConfigCommon.mk

# Inherit proprietary configuration if extracted
-include vendor/samsung/m13/BoardConfigVendor.mk

# Assert
TARGET_OTA_ASSERT_DEVICE := m13,m13ub,m13nsxx,m13nseea,m13ins

# Architecture tweaks (Exynos 850 Cortex-A55 lacks dotprod; compile as cortex-a53)
TARGET_CPU_VARIANT := cortex-a53
TARGET_CPU_VARIANT_RUNTIME := cortex-a55
TARGET_2ND_CPU_VARIANT := cortex-a53
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a55

# Boot Image (Stock SM-M135M header v2 parameters)
BOARD_BOOT_HEADER_VERSION := 2
BOARD_KERNEL_BASE := 0x10000000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_KERNEL_CMDLINE := androidboot.hardware=exynos850 loop.max_part=7
BOARD_MKBOOTIMG_ARGS := --base 0x10000000
BOARD_MKBOOTIMG_ARGS += --dtb_offset 0x00000000
BOARD_MKBOOTIMG_ARGS += --header_version 2
BOARD_MKBOOTIMG_ARGS += --kernel_offset 0x00008000
BOARD_MKBOOTIMG_ARGS += --pagesize 2048
BOARD_MKBOOTIMG_ARGS += --ramdisk_offset 0x01000000
BOARD_MKBOOTIMG_ARGS += --tags_offset 0x00000100

# Camera sensors (Verified directly from SM-M135M stock dtbo.img)
# Rear Main: 50MP S5KJN1 | Rear UW: 5MP GC5035 | Rear Depth: 2MP GC02M1 | Front: 8MP GC08A3
$(call soong_config_set,exynos_camera,back_camera_sensor,SENSOR_NAME_S5KJN1)
$(call soong_config_set,exynos_camera,back_2_camera_sensor,SENSOR_NAME_GC5035)
$(call soong_config_set,exynos_camera,back_3_camera_sensor,SENSOR_NAME_GC02M1)
$(call soong_config_set,exynos_camera,front_camera_sensor,SENSOR_NAME_GC08A3)

# Display (6.6" 1080x2408 FHD+ PLS LCD)
TARGET_SCREEN_DENSITY := 450

# DTB / DTBO (SM-M135M exact hw_rev ranges from kernel DTS)
BOARD_DTB_CFG := $(DEVICE_PATH)/configs/kernel/exynos850.cfg
BOARD_DTBO_CFG := $(DEVICE_PATH)/configs/kernel/m13.cfg
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_KERNEL_SEPARATED_DTBO := true

# Dynamic Partitions (super)
BOARD_SUPER_PARTITION_GROUPS := samsung_dynamic_partitions
BOARD_SUPER_PARTITION_SIZE := 6308233216
BOARD_SAMSUNG_DYNAMIC_PARTITIONS_SIZE := 6304038912
BOARD_SAMSUNG_DYNAMIC_PARTITIONS_PARTITION_LIST := \
    odm \
    product \
    system \
    system_ext \
    vendor

# Kernel (Samsung OSS SM-M135M / Exynos 850 Linux 4.19)
TARGET_KERNEL_CONFIG := exynos850-m13nsxx_defconfig
TARGET_KERNEL_SOURCE := kernel/samsung/m13
TARGET_KERNEL_ADDITIONAL_FLAGS += \
    PLATFORM_VERSION=13 \
    ANDROID_MAJOR_VERSION=t

# Partitions (SM-M135M stock sizes)
BOARD_BOOTIMAGE_PARTITION_SIZE := 55574528
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 55574528
BOARD_DTBOIMG_PARTITION_SIZE := 8388608
BOARD_FLASH_BLOCK_SIZE := 131072 # (BOARD_KERNEL_PAGESIZE * 64)

# Properties
TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop

# Recovery
BOARD_INCLUDE_RECOVERY_DTBO := true
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/configs/init/fstab.exynos850

# SELinux
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/vendor

# VINTF
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE += $(DEVICE_PATH)/configs/vintf/device_framework_matrix.xml
