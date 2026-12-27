#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from generic products, most specific first
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/languages_full.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/non_ab_device.mk)

# Inherit from m13 device
$(call inherit-product, device/samsung/m13/device.mk)

# Boot Animation (1080x2408 FHD+)
TARGET_SCREEN_HEIGHT := 2408
TARGET_SCREEN_WIDTH := 1080

# Inherit common LineageOS phone configuration
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

# Device identifier (must come after all inclusions)
PRODUCT_DEVICE := m13
PRODUCT_NAME := lineage_m13
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-M135M
PRODUCT_MANUFACTURER := samsung
PRODUCT_SHIPPING_API_LEVEL := 31

PRODUCT_GMS_CLIENTID_BASE := android-samsung-ss

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="m13ub-user 14 UP1A.231005.007 M135MUBSEEZE2 release-keys" \
    BuildFingerprint=samsung/m13ub/m13:14/UP1A.231005.007/M135MUBSEEZE2:user/release-keys \
    DeviceProduct=m13ub \
    SystemName=m13ub
