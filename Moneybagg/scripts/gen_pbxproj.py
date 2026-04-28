#!/usr/bin/env python3
"""Generate Moneybagg.xcodeproj/project.pbxproj from on-disk Swift sources."""
from __future__ import annotations

import hashlib
from pathlib import Path


def uid(seed: str) -> str:
    return hashlib.sha1(seed.encode()).hexdigest()[:24].upper()


def main() -> None:
    repo = Path(__file__).resolve().parents[1]
    moneybagg_root = repo / "Moneybagg"
    swift_files = sorted(moneybagg_root.rglob("*.swift"))

    rel_swift = [p.relative_to(moneybagg_root).as_posix() for p in swift_files]

    file_refs: dict[str, str] = {}
    for rel in rel_swift:
        file_refs[rel] = uid("FILE:" + rel)

    file_refs["Resources/Info.plist"] = uid("FILE:Resources/Info.plist")
    file_refs["Resources/Assets.xcassets"] = uid("FILE:Resources/Assets.xcassets")

    build_files = {k: uid("BUILD:" + k) for k in file_refs if k.endswith(".swift")}
    build_assets = uid("BUILD:Resources/Assets.xcassets")

    native_target = uid("NATIVETARGET")
    sources_phase = uid("SOURCESPHASE")
    frameworks_phase = uid("FWPHASE")
    resources_phase = uid("RESPHASE")
    main_group = uid("MAINGROUP")
    products_group = uid("PRODUCTS")
    app_ref = uid("PRODUCTREF")
    project_obj = uid("PROJECTOBJ")
    xc_config_list_target = uid("XCCONFIGTARGET")
    xc_config_list_project = uid("XCCONFIGPROJ")
    debug_cfg = uid("DEBUGCFG")
    release_cfg = uid("RELEASECFG")
    proj_debug = uid("PROJDEBUG")
    proj_release = uid("PROJRELEASE")
    moneybagg_group = uid("GROUPMONEYBAGG")

    lines: list[str] = []
    lines.append("// !$*UTF8*$!")
    lines.append("{")
    lines.append("\tarchiveVersion = 1;")
    lines.append("\tclasses = {};")
    lines.append("\tobjectVersion = 56;")
    lines.append("\tobjects = {")

    lines.append("/* Begin PBXBuildFile section */")
    for rel in sorted(build_files.keys()):
        bid = build_files[rel]
        ref = file_refs[rel]
        name = Path(rel).name
        lines.append(f"\t\t{bid} /* {name} in Sources */ = {{isa = PBXBuildFile; fileRef = {ref} /* {name} */; }};")
    lines.append(
        f"\t\t{build_assets} /* Assets.xcassets in Resources */ = {{isa = PBXBuildFile; fileRef = {file_refs['Resources/Assets.xcassets']} /* Assets.xcassets */; }};"
    )
    lines.append("/* End PBXBuildFile section */")

    lines.append("/* Begin PBXFileReference section */")
    lines.append(
        f"\t\t{app_ref} /* Moneybagg.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = Moneybagg.app; sourceTree = BUILT_PRODUCTS_DIR; }};"
    )
    for rel in sorted(file_refs.keys()):
        ref = file_refs[rel]
        if rel.endswith(".swift"):
            lines.append(
                f"\t\t{ref} /* {Path(rel).name} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = {rel}; sourceTree = \"<group>\"; }};"
            )
        elif rel.endswith(".plist"):
            lines.append(
                f"\t\t{ref} /* Info.plist */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = {rel}; sourceTree = \"<group>\"; }};"
            )
        elif rel.endswith(".xcassets"):
            lines.append(
                f"\t\t{ref} /* Assets.xcassets */ = {{isa = PBXFileReference; lastKnownFileType = folder.assetcatalog; path = {rel}; sourceTree = \"<group>\"; }};"
            )
    lines.append("/* End PBXFileReference section */")

    lines.append("/* Begin PBXGroup section */")
    swift_children = ", ".join(f"{file_refs[r]} /* {Path(r).name} */" for r in sorted(file_refs.keys()) if r.endswith(".swift"))
    res_children = f"{file_refs['Resources/Info.plist']} /* Info.plist */, {file_refs['Resources/Assets.xcassets']} /* Assets.xcassets */"
    lines.append(
        f"\t\t{moneybagg_group} = {{isa = PBXGroup; children = ({swift_children}, {res_children},); path = Moneybagg; sourceTree = \"<group>\"; }};"
    )
    lines.append(
        f"\t\t{products_group} = {{isa = PBXGroup; children = ({app_ref} /* Moneybagg.app */,); name = Products; sourceTree = \"<group>\"; }};"
    )
    lines.append(
        f"\t\t{main_group} = {{isa = PBXGroup; children = ({moneybagg_group} /* Moneybagg */, {products_group} /* Products */,); sourceTree = \"<group>\"; }};"
    )
    lines.append("/* End PBXGroup section */")

    lines.append("/* Begin PBXNativeTarget section */")
    lines.append(
        f"\t\t{native_target} /* Moneybagg */ = {{\n"
        f"\t\t\tisa = PBXNativeTarget;\n"
        f"\t\t\tbuildConfigurationList = {xc_config_list_target} /* Build configuration list for PBXNativeTarget \"Moneybagg\" */;\n"
        f"\t\t\tbuildPhases = (\n"
        f"\t\t\t\t{sources_phase} /* Sources */,\n"
        f"\t\t\t\t{frameworks_phase} /* Frameworks */,\n"
        f"\t\t\t\t{resources_phase} /* Resources */,\n"
        f"\t\t\t);\n"
        f"\t\t\tbuildRules = ();\n"
        f"\t\t\tdependencies = ();\n"
        f"\t\t\tname = Moneybagg;\n"
        f"\t\t\tproductName = Moneybagg;\n"
        f"\t\t\tproductReference = {app_ref} /* Moneybagg.app */;\n"
        f"\t\t\tproductType = \"com.apple.product-type.application\";\n"
        f"\t\t}};"
    )
    lines.append("/* End PBXNativeTarget section */")

    lines.append("/* Begin PBXProject section */")
    lines.append(
        f"\t\t{project_obj} /* Project object */ = {{\n"
        f"\t\t\tisa = PBXProject;\n"
        f"\t\t\tattributes = {{LastSwiftUpdateCheck = 1600; LastUpgradeCheck = 1600; BuildIndependentTargetsInParallel = 1;}};\n"
        f"\t\t\tbuildConfigurationList = {xc_config_list_project} /* Build configuration list for PBXProject \"Moneybagg\" */;\n"
        f"\t\t\tcompatibilityVersion = \"Xcode 14.0\";\n"
        f"\t\t\tdevelopmentRegion = en;\n"
        f"\t\t\thasScannedForEncodings = 0;\n"
        f"\t\t\tknownRegions = (en, Base, es);\n"
        f"\t\t\tmainGroup = {main_group};\n"
        f"\t\t\tproductRefGroup = {products_group} /* Products */;\n"
        f"\t\t\tprojectDirPath = \"\";\n"
        f"\t\t\tprojectRoot = \"\";\n"
        f"\t\t\ttargets = ({native_target} /* Moneybagg */,);\n"
        f"\t\t}};"
    )
    lines.append("/* End PBXProject section */")

    lines.append("/* Begin PBXResourcesBuildPhase section */")
    lines.append(
        f"\t\t{resources_phase} /* Resources */ = {{\n"
        f"\t\t\tisa = PBXResourcesBuildPhase;\n"
        f"\t\t\tbuildActionMask = 2147483647;\n"
        f"\t\t\tfiles = (\n"
        f"\t\t\t\t{build_assets} /* Assets.xcassets in Resources */,\n"
        f"\t\t\t);\n"
        f"\t\t\trunOnlyForDeploymentPostprocessing = 0;\n"
        f"\t\t}};"
    )
    lines.append("/* End PBXResourcesBuildPhase section */")

    src_files_list = "\n".join(
        f"\t\t\t\t{build_files[k]} /* {Path(k).name} in Sources */," for k in sorted(build_files.keys())
    )
    lines.append("/* Begin PBXSourcesBuildPhase section */")
    lines.append(
        f"\t\t{sources_phase} /* Sources */ = {{\n"
        f"\t\t\tisa = PBXSourcesBuildPhase;\n"
        f"\t\t\tbuildActionMask = 2147483647;\n"
        f"\t\t\tfiles = (\n{src_files_list}\n"
        f"\t\t\t);\n"
        f"\t\t\trunOnlyForDeploymentPostprocessing = 0;\n"
        f"\t\t}};"
    )
    lines.append("/* End PBXSourcesBuildPhase section */")

    lines.append("/* Begin PBXFrameworksBuildPhase section */")
    lines.append(
        f"\t\t{frameworks_phase} /* Frameworks */ = {{\n"
        f"\t\t\tisa = PBXFrameworksBuildPhase;\n"
        f"\t\t\tbuildActionMask = 2147483647;\n"
        f"\t\t\tfiles = ();\n"
        f"\t\t\trunOnlyForDeploymentPostprocessing = 0;\n"
        f"\t\t}};"
    )
    lines.append("/* End PBXFrameworksBuildPhase section */")

    lines.append("/* Begin XCBuildConfiguration section */")
    common_target = (
        "\n\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;"
        "\n\t\t\t\tASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;"
        "\n\t\t\t\tASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;"
        "\n\t\t\t\tCLANG_ENABLE_MODULES = YES;"
        "\n\t\t\t\tCODE_SIGN_STYLE = Automatic;"
        "\n\t\t\t\tCURRENT_PROJECT_VERSION = 1;"
        "\n\t\t\t\tDEVELOPMENT_TEAM = \"\";"
        "\n\t\t\t\tENABLE_PREVIEWS = YES;"
        "\n\t\t\t\tGENERATE_INFOPLIST_FILE = NO;"
        "\n\t\t\t\tINFOPLIST_FILE = Moneybagg/Resources/Info.plist;"
        "\n\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 17.0;"
        "\n\t\t\t\tLD_RUNPATH_SEARCH_PATHS = \"$(inherited) @executable_path/Frameworks\";"
        "\n\t\t\t\tMARKETING_VERSION = 1.0;"
        "\n\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = gg.moneyba.Moneybagg;"
        "\n\t\t\t\tPRODUCT_NAME = \"$(TARGET_NAME)\";"
        "\n\t\t\t\tSDKROOT = iphoneos;"
        "\n\t\t\t\tSUPPORTED_PLATFORMS = \"iphoneos iphonesimulator\";"
        "\n\t\t\t\tSWIFT_EMIT_LOC_STRINGS = YES;"
        "\n\t\t\t\tSWIFT_VERSION = 6.0;"
        "\n\t\t\t\tTARGETED_DEVICE_FAMILY = \"1,2\";"
    )
    lines.append(
        f"\t\t{debug_cfg} /* Debug */ = {{\n"
        f"\t\t\tisa = XCBuildConfiguration;\n"
        f"\t\t\tbuildSettings = {{{common_target}\n"
        f"\n\t\t\t\tSWIFT_ACTIVE_COMPILATION_CONDITIONS = DEBUG;\n"
        f"\t\t\t}};\n"
        f"\t\t\tname = Debug;\n"
        f"\t\t}};"
    )
    lines.append(
        f"\t\t{release_cfg} /* Release */ = {{\n"
        f"\t\t\tisa = XCBuildConfiguration;\n"
        f"\t\t\tbuildSettings = {{{common_target}\n"
        f"\n\t\t\t\tSWIFT_COMPILATION_MODE = wholemodule;\n"
        f"\t\t\t}};\n"
        f"\t\t\tname = Release;\n"
        f"\t\t}};"
    )
    lines.append(
        f"\t\t{proj_debug} /* Debug */ = {{\n"
        f"\t\t\tisa = XCBuildConfiguration;\n"
        f"\t\t\tbuildSettings = {{\n"
        f"\t\t\t\tSWIFT_VERSION = 6.0;\n"
        f"\t\t\t}};\n"
        f"\t\t\tname = Debug;\n"
        f"\t\t}};"
    )
    lines.append(
        f"\t\t{proj_release} /* Release */ = {{\n"
        f"\t\t\tisa = XCBuildConfiguration;\n"
        f"\t\t\tbuildSettings = {{\n"
        f"\t\t\t\tSWIFT_VERSION = 6.0;\n"
        f"\t\t\t}};\n"
        f"\t\t\tname = Release;\n"
        f"\t\t}};"
    )
    lines.append("/* End XCBuildConfiguration section */")

    lines.append("/* Begin XCConfigurationList section */")
    lines.append(
        f"\t\t{xc_config_list_target} /* Build configuration list for PBXNativeTarget \"Moneybagg\" */ = {{\n"
        f"\t\t\tisa = XCConfigurationList;\n"
        f"\t\t\tbuildConfigurations = ({debug_cfg} /* Debug */, {release_cfg} /* Release */,);\n"
        f"\t\t\tdefaultConfigurationIsVisible = 0;\n"
        f"\t\t\tdefaultConfigurationName = Release;\n"
        f"\t\t}};"
    )
    lines.append(
        f"\t\t{xc_config_list_project} /* Build configuration list for PBXProject \"Moneybagg\" */ = {{\n"
        f"\t\t\tisa = XCConfigurationList;\n"
        f"\t\t\tbuildConfigurations = ({proj_debug} /* Debug */, {proj_release} /* Release */,);\n"
        f"\t\t\tdefaultConfigurationIsVisible = 0;\n"
        f"\t\t\tdefaultConfigurationName = Release;\n"
        f"\t\t}};"
    )
    lines.append("/* End XCConfigurationList section */")

    lines.append("\t};")
    lines.append(f"\trootObject = {project_obj} /* Project object */;")
    lines.append("}")

    out = repo / "Moneybagg.xcodeproj" / "project.pbxproj"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"Wrote {out} ({len(swift_files)} Swift files)")


if __name__ == "__main__":
    main()
