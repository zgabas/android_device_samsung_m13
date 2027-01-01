#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/samsung/m13

# Inherit from the Exynos 850 (Linux 4.19) common tree
$(call inherit-product, device/samsung/a21s-common/common.mk)

# Inherit device-specific proprietary blobs (after running ./extract-files.py)
$(call inherit-product-if-exists, vendor/samsung/m13/m13-vendor.mk)

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)

# Dalvik VM heap configuration (4GB RAM SM-M135M)
$(call inherit-product, frameworks/native/build/phone-xhdpi-4096-dalvik-heap.mk)

# Display density (1080x2408 FHD+, 450dpi)
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := xxhdpi
PRODUCT_AAPT_PREBUILT_DPI := xxxhdpi xxhdpi xhdpi hdpi

# Init, ZRAM, Power & Audio configs (SM-M135M specific; fstab.exynos850 is provided by a21s-common)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/init/init.m13.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.m13.rc \
    $(LOCAL_PATH)/configs/init/init.ramplus.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.ramplus.rc \
    $(LOCAL_PATH)/configs/init/fstab.ramplus:$(TARGET_COPY_OUT_VENDOR)/etc/fstab.ramplus \
    $(LOCAL_PATH)/configs/powerhint.json:$(TARGET_COPY_OUT_VENDOR)/etc/powerhint.json \
    $(LOCAL_PATH)/configs/audio/mixer_paths.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_paths.xml \
    $(LOCAL_PATH)/configs/audio/mixer_gains.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_gains.xml \
    $(LOCAL_PATH)/configs/sensors/hals.conf:$(TARGET_COPY_OUT_VENDOR)/etc/sensors/hals.conf

# Overlays (1080x2408 Infinity-V cutout, side FP, 5000mAh power profile)
PRODUCT_PACKAGES += \
    FrameworkResOverlayM13 \
    SystemUIOverlayM13 \
    TetheringConfigOverlayM13 \
    sensors.protos

# Fingerprint (Goodix GW3X side-mounted sensor on power button)
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.fingerprint.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.fingerprint.xml

# Kernel 4.19.198 stock SM-M135M does not backport 4.19.325 UFFD GC configs
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false

