load("@bazel_skylib//rules:copy_file.bzl", "copy_file")
load("@rules_pkg//pkg:install.bzl", "pkg_install")
load("@rules_pkg//pkg:mappings.bzl", "pkg_files", "strip_prefix")
load("//build/bazel_common_rules/dist:dist.bzl", "copy_to_dist_dir")
load("//build/kernel/kleaf:hermetic_tools.bzl", "hermetic_genrule")
load("//build/kernel/kleaf:kernel.bzl", "ddk_uapi_headers")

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

_techpack_uapi_headers = {
    # keep sorted
    "audio": ("qcom/opensource/audio-kernel:audio_uapi_headers", "include/uapi/audio"),
    "display": ("qcom/opensource/display-drivers:uapi_headers", "include/uapi"),
    "ipa": ("qcom/opensource/dataipa:dataipa_uapi_headers", "include/uapi"),
}

def _define_pong_uapi_headers():
    techpack_archives = []
    for name, (src, prefix) in _techpack_uapi_headers.items():
        ddk_uapi_headers(
            name = "pong_{}_uapi_headers".format(name),
            srcs = [_modules_root + src],
            out = "{}-uapi-headers.tar.gz".format(name),
            kernel_build = ":{}".format(_target),
            strip_prefix = prefix,
        )
        techpack_archives.append(":pong_{}_uapi_headers".format(name))

    hermetic_genrule(
        name = "pong_merged_uapi_headers",
        srcs = [":{}_merged_kernel_uapi_headers".format(_target)] + techpack_archives,
        outs = ["pong_kernel-uapi-headers.tar.gz"],
        cmd = """
            mkdir -p intermediate_dir
            for file in $(SRCS)
            do
            tar xf $$file -C intermediate_dir
            done
            tar czf $(OUTS) -C intermediate_dir usr/
            rm -rf intermediate_dir
        """,
    )

    copy_file(
        name = "pong_uapi_headers",
        src = ":pong_merged_uapi_headers",
        out = "pong/uapi_headers/kernel-uapi-headers.tar.gz",
    )

    pkg_files(
        name = "pong_uapi_headers_dist_files",
        srcs = [":pong_uapi_headers"],
        strip_prefix = strip_prefix.files_only(),
        visibility = ["//visibility:private"],
    )

    pkg_install(
        name = "pong_uapi_headers_dist",
        srcs = [":pong_uapi_headers_dist_files"],
        destdir = "out/msm-kernel-pong/dist",
    )

def define_pong():
    _define_pong_uapi_headers()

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
