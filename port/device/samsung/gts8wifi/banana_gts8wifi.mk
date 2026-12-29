#
# Copyright (C) 2025 The LineageOS Project
# Copyright (C) 2025-2026 BananaDroid Port for gts8wifi
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base.mk)

# Inherit some common BananaDroid stuff.
$(call inherit-product, vendor/banana/config/common.mk)

# Inherit from gts8wifi device
$(call inherit-product, device/samsung/gts8wifi/device.mk)

# Device identifier
PRODUCT_DEVICE := gts8wifi
PRODUCT_NAME := banana_gts8wifi
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-X700
PRODUCT_MANUFACTURER := samsung

PRODUCT_GMS_CLIENTID_BASE := android-samsung-ss

# BananaDroid specific flags
BANANA_BUILD_TYPE ?= UNOFFICIAL
TARGET_BOOT_ANIMATION_RES := 1600
TARGET_ENABLE_BLUR := true
TARGET_GAPPS_ARCH := arm64

# Android 14 build property overrides (build/make/core/sysprop.mk)
PRODUCT_BUILD_PROP_OVERRIDES += \
    PRIVATE_BUILD_DESC="gts8wifixx-user 15 AP3A.240905.015.A2 X700XXS9DYF4 release-keys" \
    TARGET_DEVICE=gts8wifi \
    TARGET_PRODUCT=gts8wifixx

BUILD_FINGERPRINT := samsung/gts8wifixx/gts8wifi:15/AP3A.240905.015.A2/X700XXS9DYF4:user/release-keys
