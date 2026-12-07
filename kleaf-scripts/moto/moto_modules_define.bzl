load("//build/kernel/kleaf:kernel.bzl", "ddk_module")
load(":moto_product.bzl", "build_target", "build_variant")

def split_lable(lable):
    parts = lable.split(":")
    return parts[0], parts[1]


def moto_ddk_module(
    name,
    srcs = None,
    hdrs = None,
    deps = None,
    deps_ext = None,
    includes = None,
    conditional_srcs = {},
    linux_includes = None,
    out = None,
    local_defines = None,
    copts = None):

    module_name = "{}_{}_{}".format(build_target, build_variant, name)

    if out == None:
        out = name + ".ko"

    module_all_deps = []

    if deps:
        for dep in deps:
            module_all_deps.append(dep)
    if deps_ext:
        for dep in deps_ext:
            dep_package, dep_target_name = split_lable(dep)
            if dep_package == "//vendor/motorola/sm8845":
                module_all_deps.append("{}:{}_{}/{}".format(dep_package, build_target, build_variant, dep_target_name))
            else:
                module_all_deps.append("{}:{}_{}_{}".format(dep_package, build_target, build_variant, dep_target_name))
    module_all_deps.append("//vendor/motorola/sm8845:{}_{}_config".format(build_target, build_variant,))

    ddk_module(
        name = module_name,
        srcs = srcs,
        out = "{}".format(out),
        local_defines = local_defines,
        includes = includes,
        conditional_srcs = conditional_srcs,
        linux_includes = linux_includes,
        hdrs = hdrs,
        copts = copts,
        deps = ["//vendor/motorola/sm8845:all_headers"] + ["//vendor/motorola/sm8845-modules/motorola:moto_modules_ddk_headers"] + module_all_deps,
        kernel_build = "//vendor/motorola/sm8845:{}_{}_base_kernel".format(build_target, build_variant),
        visibility = ["//visibility:public"]
    )

    # No copy_to_dist_dir() here: the rule is not available in this tree, and
    # motorola's wrapper pointed it at out/target/product/<target>/dlkm/lib/modules,
    # which no dist target ever ran and kernel.mk never reads. These modules are
    # packaged into the canoe dist through techpack_modules.bzl instead.
