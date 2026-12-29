#
# Copyright (C) 2025 The LineageOS Project
# Copyright (C) 2025-2026 BananaDroid Port for gts8wifi
#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),gts8wifi)
include $(call all-subdir-makefiles,$(LOCAL_PATH))
include $(CLEAR_VARS)

# Vendor firmware mountpoints (replaces A15 mkdir Soong modules)
BT_FIRMWARE_MOUNT_POINT := $(TARGET_OUT_VENDOR)/bt_firmware
$(BT_FIRMWARE_MOUNT_POINT): $(LOCAL_INSTALLED_MODULE)
	@echo "Creating $(BT_FIRMWARE_MOUNT_POINT)"
	@mkdir -p $@

DSP_MOUNT_POINT := $(TARGET_OUT_VENDOR)/dsp
$(DSP_MOUNT_POINT): $(LOCAL_INSTALLED_MODULE)
	@echo "Creating $(DSP_MOUNT_POINT)"
	@mkdir -p $@

FIRMWARE_MOUNT_POINT := $(TARGET_OUT_VENDOR)/firmware_mnt
$(FIRMWARE_MOUNT_POINT): $(LOCAL_INSTALLED_MODULE)
	@echo "Creating $(FIRMWARE_MOUNT_POINT)"
	@mkdir -p $@

FIRMWARE_MODEM_MOUNT_POINT := $(TARGET_OUT_VENDOR)/firmware-modem
$(FIRMWARE_MODEM_MOUNT_POINT): $(LOCAL_INSTALLED_MODULE)
	@echo "Creating $(FIRMWARE_MODEM_MOUNT_POINT)"
	@mkdir -p $@

ALL_DEFAULT_INSTALLED_MODULES += \
	$(BT_FIRMWARE_MOUNT_POINT) \
	$(DSP_MOUNT_POINT) \
	$(FIRMWARE_MOUNT_POINT) \
	$(FIRMWARE_MODEM_MOUNT_POINT)

# Qualcomm RFS symlinks (replaces LineageOS 22.2 hardware/qcom-caf/common/common.mk)
RFS_MSM_ADSP_SYMLINKS := $(TARGET_OUT_VENDOR)/rfs/msm/adsp/
$(RFS_MSM_ADSP_SYMLINKS): $(LOCAL_INSTALLED_MODULE)
	@echo "Creating RFS MSM ADSP folder structure: $@"
	@rm -rf $@/*
	@mkdir -p $@/readonly/vendor
	$(hide) ln -sf /data/vendor/tombstones/rfs/lpass $@/ramdumps
	$(hide) ln -sf /mnt/vendor/persist/rfs/msm/adsp $@/readwrite
	$(hide) ln -sf /mnt/vendor/persist/rfs/shared $@/shared
	$(hide) ln -sf /mnt/vendor/persist/hlos_rfs/shared $@/hlos
	$(hide) ln -sf /vendor/firmware_mnt $@/readonly/firmware
	$(hide) ln -sf /vendor/firmware $@/readonly/vendor/firmware

RFS_MSM_CDSP_SYMLINKS := $(TARGET_OUT_VENDOR)/rfs/msm/cdsp/
$(RFS_MSM_CDSP_SYMLINKS): $(LOCAL_INSTALLED_MODULE)
	@echo "Creating RFS MSM CDSP folder structure: $@"
	@rm -rf $@/*
	@mkdir -p $@/readonly/vendor
	$(hide) ln -sf /data/vendor/tombstones/rfs/cdsp $@/ramdumps
	$(hide) ln -sf /mnt/vendor/persist/rfs/msm/cdsp $@/readwrite
	$(hide) ln -sf /mnt/vendor/persist/rfs/shared $@/shared
	$(hide) ln -sf /mnt/vendor/persist/hlos_rfs/shared $@/hlos
	$(hide) ln -sf /vendor/firmware_mnt $@/readonly/firmware
	$(hide) ln -sf /vendor/firmware $@/readonly/vendor/firmware

RFS_MSM_MPSS_SYMLINKS := $(TARGET_OUT_VENDOR)/rfs/msm/mpss/
$(RFS_MSM_MPSS_SYMLINKS): $(LOCAL_INSTALLED_MODULE)
	@echo "Creating RFS MSM MPSS folder structure: $@"
	@rm -rf $@/*
	@mkdir -p $@/readonly/vendor
	$(hide) ln -sf /data/vendor/tombstones/rfs/modem $@/ramdumps
	$(hide) ln -sf /mnt/vendor/persist/rfs/msm/mpss $@/readwrite
	$(hide) ln -sf /mnt/vendor/persist/rfs/shared $@/shared
	$(hide) ln -sf /mnt/vendor/persist/hlos_rfs/shared $@/hlos
	$(hide) ln -sf /vendor/firmware-modem $@/readonly/firmware
	$(hide) ln -sf /vendor/firmware $@/readonly/vendor/firmware

RFS_MSM_SLPI_SYMLINKS := $(TARGET_OUT_VENDOR)/rfs/msm/slpi/
$(RFS_MSM_SLPI_SYMLINKS): $(LOCAL_INSTALLED_MODULE)
	@echo "Creating RFS MSM SLPI folder structure: $@"
	@rm -rf $@/*
	@mkdir -p $@/readonly/vendor
	$(hide) ln -sf /data/vendor/tombstones/rfs/slpi $@/ramdumps
	$(hide) ln -sf /mnt/vendor/persist/rfs/msm/slpi $@/readwrite
	$(hide) ln -sf /mnt/vendor/persist/rfs/shared $@/shared
	$(hide) ln -sf /mnt/vendor/persist/hlos_rfs/shared $@/hlos
	$(hide) ln -sf /vendor/firmware_mnt $@/readonly/firmware
	$(hide) ln -sf /vendor/firmware $@/readonly/vendor/firmware

RFS_MSM_WPSS_SYMLINKS := $(TARGET_OUT_VENDOR)/rfs/msm/wpss/
$(RFS_MSM_WPSS_SYMLINKS): $(LOCAL_INSTALLED_MODULE)
	@echo "Creating RFS MSM WPSS folder structure: $@"
	@rm -rf $@/*
	@mkdir -p $@/readonly/vendor
	$(hide) ln -sf /data/vendor/tombstones/rfs/wpss $@/ramdumps
	$(hide) ln -sf /mnt/vendor/persist/rfs/msm/wpss $@/readwrite
	$(hide) ln -sf /mnt/vendor/persist/rfs/shared $@/shared
	$(hide) ln -sf /mnt/vendor/persist/hlos_rfs/shared $@/hlos
	$(hide) ln -sf /vendor/firmware_mnt $@/readonly/firmware
	$(hide) ln -sf /vendor/firmware $@/readonly/vendor/firmware

RFS_APQ_GNSS_SYMLINKS := $(TARGET_OUT_VENDOR)/rfs/apq/gnss/
$(RFS_APQ_GNSS_SYMLINKS): $(LOCAL_INSTALLED_MODULE)
	@echo "Creating RFS APQ GNSS folder structure: $@"
	@rm -rf $@/*
	@mkdir -p $@/readonly/vendor
	$(hide) ln -sf /data/vendor/tombstones/rfs/modem $@/ramdumps
	$(hide) ln -sf /mnt/vendor/persist/rfs/apq/gnss $@/readwrite
	$(hide) ln -sf /mnt/vendor/persist/rfs/shared $@/shared
	$(hide) ln -sf /mnt/vendor/persist/hlos_rfs/shared $@/hlos
	$(hide) ln -sf /vendor/firmware_mnt $@/readonly/firmware
	$(hide) ln -sf /vendor/firmware $@/readonly/vendor/firmware

ALL_DEFAULT_INSTALLED_MODULES += \
	$(RFS_MSM_ADSP_SYMLINKS) \
	$(RFS_MSM_CDSP_SYMLINKS) \
	$(RFS_MSM_MPSS_SYMLINKS) \
	$(RFS_MSM_SLPI_SYMLINKS) \
	$(RFS_MSM_WPSS_SYMLINKS) \
	$(RFS_APQ_GNSS_SYMLINKS)

# WLAN firmware symlinks (replaces A15 install_symlink modules in Android.bp)
FIRMWARE_WLAN_MDSP_SYMLINK := $(TARGET_OUT_VENDOR)/firmware/wlanmdsp.otaupdate
$(FIRMWARE_WLAN_MDSP_SYMLINK): $(LOCAL_INSTALLED_MODULE)
	@echo "Creating WLAN MDSP symlink: $@"
	@mkdir -p $(dir $@)
	$(hide) ln -sf /data/vendor/firmware/wlanmdsp.mbn $@

FIRMWARE_WLAN_MAC_SYMLINK := $(TARGET_OUT_VENDOR)/firmware/wlan/qca_cld/wlan_mac.bin
$(FIRMWARE_WLAN_MAC_SYMLINK): $(LOCAL_INSTALLED_MODULE)
	@echo "Creating WLAN MAC symlink: $@"
	@mkdir -p $(dir $@)
	$(hide) ln -sf /mnt/vendor/persist/wlan_mac.bin $@

ALL_DEFAULT_INSTALLED_MODULES += \
	$(FIRMWARE_WLAN_MDSP_SYMLINK) \
	$(FIRMWARE_WLAN_MAC_SYMLINK)

# Adreno EGL vendor symlinks (replaces A15 install_symlink modules in vendor/samsung/gts8wifi/Android.bp)
ADRENO_EGL_LIBS := libEGL_adreno.so libGLESv2_adreno.so libq3dtools_adreno.so

ADRENO_EGL_SYMLINKS_32 := $(addprefix $(TARGET_OUT_VENDOR)/lib/,$(ADRENO_EGL_LIBS))
$(ADRENO_EGL_SYMLINKS_32): $(LOCAL_INSTALLED_MODULE)
	@echo "Creating 32-bit Adreno EGL symlink: $@"
	@mkdir -p $(dir $@)
	$(hide) ln -sf /vendor/lib/egl/$(notdir $@) $@

ADRENO_EGL_SYMLINKS_64 := $(addprefix $(TARGET_OUT_VENDOR)/lib64/,$(ADRENO_EGL_LIBS))
$(ADRENO_EGL_SYMLINKS_64): $(LOCAL_INSTALLED_MODULE)
	@echo "Creating 64-bit Adreno EGL symlink: $@"
	@mkdir -p $(dir $@)
	$(hide) ln -sf /vendor/lib64/egl/$(notdir $@) $@

ALL_DEFAULT_INSTALLED_MODULES += \
	$(ADRENO_EGL_SYMLINKS_32) \
	$(ADRENO_EGL_SYMLINKS_64)

endif
