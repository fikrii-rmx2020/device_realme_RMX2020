# SPDX-License-Identifier: Apache-2.0
"""OTA releasetools extensions for RMX2020 (17.1).

Flashes dtbo/vbmeta images when present in the OTA package.
Kept minimal and Q-releasetools compatible.
"""
import common


def _add_image(info, basename, dest):
    try:
        data = info.input_zip.read("IMAGES/" + basename)
    except KeyError:
        info.script.Print("Skipping %s (not in package)" % basename)
        return
    common.ZipWriteStr(info.output_zip, basename, data)
    info.script.AppendExtra(
        'package_extract_file("%s", "%s");' % (basename, dest))


def _install_end(info):
    info.script.Print("Patching firmware images...")
    _add_image(info, "dtbo.img", "/dev/block/by-name/dtbo")
    _add_image(info, "vbmeta.img", "/dev/block/by-name/vbmeta")


def FullOTA_InstallEnd(info):
    _install_end(info)


def IncrementalOTA_InstallEnd(info):
    _install_end(info)
