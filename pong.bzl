load("//build/bazel_common_rules/dist:dist.bzl", "copy_to_dist_dir")

_target = "waipio_perf"

_modules_root = "//vendor/nothing/sm8475-modules/"

_ext_modules = [
    # keep sorted
    "nothing:{}_nothing_modules",
    "nxp/opensource/driver:{}_nxp-nci",
    "qcom/opensource/audio-kernel:{}_modules",
    "qcom/opensource/bt-kernel:{}_bt_fm_slim",
    "qcom/opensource/bt-kernel:{}_btpower",
    "qcom/opensource/camera-kernel:{}_camera",
    "qcom/opensource/dataipa:{}_gsim",
    "qcom/opensource/dataipa:{}_ipam",
    "qcom/opensource/dataipa:{}_ipanetm",
    "qcom/opensource/datarmnet-ext/aps:{}_aps",
    "qcom/opensource/datarmnet-ext/mem:{}_rmnet_mem",
    "qcom/opensource/datarmnet-ext/offload:{}_offload",
    "qcom/opensource/datarmnet-ext/perf:{}_perf",
    "qcom/opensource/datarmnet-ext/perf_tether:{}_perf_tether",
    "qcom/opensource/datarmnet-ext/sch:{}_sch",
    "qcom/opensource/datarmnet-ext/shs:{}_shs",
    "qcom/opensource/datarmnet-ext/wlan:{}_wlan",
    "qcom/opensource/datarmnet:{}_rmnet_core",
    "qcom/opensource/datarmnet:{}_rmnet_ctl",
    "qcom/opensource/display-drivers:{}_display_drivers",
    "qcom/opensource/dsp-kernel:{}_cdsp-loader",
    "qcom/opensource/dsp-kernel:{}_frpc-adsprpc",
    "qcom/opensource/eva-kernel-v1:{}_modules",
    "qcom/opensource/graphics-kernel:{}_msm_kgsl",
    "qcom/opensource/mm-drivers/msm_ext_display:{}_msm_ext_display",
    "qcom/opensource/mm-drivers/sync_fence:{}_sync_fence",
    "qcom/opensource/mmrm-driver:{}_mmrm_driver",
    "qcom/opensource/securemsm-kernel:{}_hdcp_qseecom_dlkm",
    "qcom/opensource/securemsm-kernel:{}_qce50_dlkm",
    "qcom/opensource/securemsm-kernel:{}_qcedev-mod_dlkm",
    "qcom/opensource/securemsm-kernel:{}_qseecom_dlkm",
    "qcom/opensource/securemsm-kernel:{}_smcinvoke_dlkm",
    "qcom/opensource/securemsm-kernel:{}_tz_log_dlkm",
    "qcom/opensource/synx-kernel-v1:{}_modules",
    "qcom/opensource/video-driver:{}_video_modules",
    "qcom/opensource/wlan/platform:{}_cnss2",
    "qcom/opensource/wlan/platform:{}_cnss_nl",
    "qcom/opensource/wlan/platform:{}_cnss_plat_ipc_qmi_svc",
    "qcom/opensource/wlan/platform:{}_cnss_prealloc",
    "qcom/opensource/wlan/platform:{}_cnss_utils",
    "qcom/opensource/wlan/platform:{}_wlan_firmware_service",
    "qcom/opensource/wlan/qcacld-3.0:{}_qca_cld_qca6490",
]

def define_pong():
    copy_to_dist_dir(
        name = "pong_dist",
        data = [
            # do not sort
            ":kernel_aarch64",
            ":kernel_aarch64_modules",
            ":kernel_aarch64_images_system_dlkm_image",
            ":{}".format(_target),
        ] + [_modules_root + m.format(_target) for m in _ext_modules],
        dist_dir = "out/msm-kernel-pong/dist",
        flat = True,
        wipe_dist_dir = True,
        allow_duplicate_filenames = True,
        mode_overrides = {
            # do not sort
            "**/Image": "755",
            "**/*.dtb*": "755",
            "**/*": "644",
        },
        log = "info",
    )
