#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# M25: the system definitions of the Supernova frontend
# (share/info/manifest/core/NAMESPACE/SYSTEM.json: names, folder names, BIOS,
# cores, defaults). Upstream merges one manifest per core and standalone
# emulator (roux packages/files/*, internal share/emulator/*); this does the
# same for the port:
# - every libretro core upstream knows stays listed: the frontend hides the
#   ones without a file (patch 0004), so a core the user added is offered;
# - standalone emulators: only the ones the port runs (EXTERNAL), with the
#   port's own (ADD) and the keys saved assignments use;
# - defaults and performance level from core-assign.txt.
#   core-manifests.py ROUX INTERNAL CORE_ASSIGN_TXT CORE_DIR OUT_DIR
# INTERNAL needs share/emulator/*/manifest.json (fetch-supernova.sh).
import glob
import json
import os
import shutil
import sys

LEVEL = {"performance": "extreme", "schedutil": "automatic"}


def ext(name, core, launcher, **more):
    return {"name": name, "core": core, "launcher": launcher, **more}


# upstream's external entries that stay, by core name; the rest is dropped
EXTERNAL = {"external", "ext-frotz", "ext-terminal", "ext-video", "ext-pyxel", "ext-reader", "ext-crisp",
            "ext-pico8-pixel", "ext-pico8-scale"}
ADD = {
    "Nintendo DS": {"drastic": ext("DraStic (Advanced)", "ext-drastic", "drastic.sh", control="modern"),
                    "dsperate": ext("DSperate", "ext-dsperate", "dsperate.sh", control="modern")},
    "Sony PlayStation Portable": {
        "ppsspp": ext("PPSSPP v2.0 (jokubasver)", "ext-ppsspp", "ppsspp.sh", control="modern"),
        "davpsp": ext("DavPSP (DavOS)", "ext-davpsp", "ppsspp.sh", control="modern")},
    "Nintendo 3DS": {"pocketnative": ext("Pocket Native", "ext-pocketnative", "pocketnative.sh", control="modern")},
    "Sony PlayStation": {"davstation": ext("DavStation (DavOS)", "ext-davstation", "davstation.sh", control="modern")},
    "Sega Dreamcast": {
        "flycast-sa": ext("Flycast v2.7 (jokubasver)", "ext-flycast", "flycast.sh", control="modern"),
        "davcast": ext("DavCast (DavOS)", "ext-davcast", "flycast.sh", control="modern")},
    "Sega Saturn": {
        "yabasanshiro-sa": ext("YabaSanshiro - Standalone (dArkOSen)", "ext-yabasanshiro", "yabasanshiro.sh",
                               control="modern"),
        "yabasanshiro-pirry": ext("YabaSanshiro - Pirry", "ext-yabasanshiro-pirry", "yabasanshiro.sh",
                                  control="modern")},
    "Nintendo N64": {
        "mupen64plus - standalone - rice": ext("Mupen64Plus - Standalone - Rice", "ext-mupen64plus-rice",
                                               "mupen64plus.sh", control="modern"),
        "mupen64plus - standalone - glide": ext("Mupen64Plus - Standalone - Glide", "ext-mupen64plus-gliden64",
                                                   "mupen64plus.sh", control="modern")},
    "ScummVM": {"scummvm-sa": ext("ScummVM - Standalone", "ext-scummvm", "scummvm.sh")},
    # T3 round 41: Extras of 2606 that 2612 replaced by cores this port does
    # not have (AnyBOR, LibReXRoar) or left out; the first game installs them
    "OpenBOR": {f"openbor v{v} - standalone": ext(f"OpenBOR v{v} - Standalone", f"ext-openbor{v}", "openbor.sh")
                for v in ("7530", "7142", "6412", "4432")},
    "Dragon and Tandy": {"xroar": ext("XRoar (CoCo 2)", "ext-xroar", "xroar.sh"),
                         "xroar - coco 3": ext("XRoar (CoCo 3)", "coco3", "xroar.sh"),
                         "xroar - dragon 64": ext("XRoar (Dragon 64)", "dragon64", "xroar.sh")},
    "Crisp Game Lib": {"crisp": ext("Crisp Game Lib", "ext-crisp", "crisp.sh")},
    "Book Reader": {"mreader landscape": ext("mReader (Landscape)", "ext-mreader-landscape", "mreader.sh"),
                    "mreader portrait": ext("mReader (Portrait)", "ext-mreader-portrait", "mreader.sh")},
}
ADD_LIBRETRO = {
    "Nintendo N64": {"mupen64plus-pirry": {"name": "Mupen64Plus - Pirry", "core": "mupen64plus_pirry_libretro.so",
                                           "config": "Mupen64Plus-Next", "bios_required": 0}},
}
# upstream's cores the image leaves out: (system, core): the one that takes
# over as the default. Decision 123: the libretro Flycast, slower than Flycast VL
DROP = {("Sega Dreamcast", "flycast"): "flycastvl", ("Sega Atomiswave Naomi", "flycast"): "flycastvl"}
# systems no manifest of upstream defines for this device
SYSTEMS = {"Nintendo 3DS": ("Nintendo", {"catalogue": "Nintendo 3DS", "lookup": 0, "default": "pocketnative",
                                         "friendly": ["nintendo3ds", "n3ds", "3ds"], "bios": []}),
           "Crisp Game Lib": ("Game Engine", {"catalogue": "Crisp Game Lib Portable", "lookup": 0,
                                              "default": "crisp", "friendly": ["cglpsdl2", "crisp"], "bios": []})}


def main(roux, internal, table, core_dir, out):
    db, space = {}, {}
    files = glob.glob(f"{roux}/packages/files/**/manifest.json", recursive=True)
    more = glob.glob(f"{internal}/share/emulator/*/manifest.json")
    if len(files) < 100 or not more:
        sys.exit("core-manifests: upstream manifests missing")
    for path in sorted(files) + sorted(more):
        with open(path, encoding="utf-8") as fh:
            systems = json.load(fh)["systems"]
        for ns, group in systems.items():
            for system, node in group.items():
                entry = db.setdefault(system, {"libretro": {}, "external": {}})
                space[system] = ns
                for key, value in node.items():
                    if key == "external":
                        value = {k: e for k, e in value.items() if e["core"] in EXTERNAL}
                    if key in ("libretro", "external"):
                        entry[key].update(value)
                    else:
                        entry[key] = value
    for system, (ns, node) in SYSTEMS.items():
        space[system] = ns
        db.setdefault(system, {"libretro": {}, "external": {}}).update(node)
    for section, extra in (("external", ADD), ("libretro", ADD_LIBRETRO)):
        for system, entries in extra.items():
            db[system][section].update(entries)
    for (system, key), other in DROP.items():
        del db[system]["libretro"][key]
        if other not in db[system]["libretro"]:
            sys.exit(f"core-manifests: {system}: no {other}")
        if db[system].get("default") == key:
            db[system]["default"] = other

    for line in open(table, encoding="utf-8"):
        if line.startswith("#") or not line.strip():
            continue
        folder, core, system, launch, level = line.rstrip("\n").split("|")
        if system not in db:
            sys.exit(f"core-manifests: {folder}: no system {system!r}")
        if core.endswith(".so") and not os.path.isfile(os.path.join(core_dir, core)):
            print(f"core-manifests: {folder}: {core} not in the image, upstream's default stays")
            continue
        db[system]["governor"] = LEVEL[level]
        section = "libretro" if launch.startswith("mu-") else "external"
        key = launch[3:] if section == "libretro" else launch.removeprefix("ext-")
        if key not in db[system][section]:
            sys.exit(f"core-manifests: {folder}: no {section} core {key!r} for {system!r}: {list(db[system][section])}")
        db[system].update(default=key, runtime="pickles" if section == "libretro" else "external")

    shutil.rmtree(out, ignore_errors=True)
    count = 0
    for system, node in sorted(db.items()):
        if "catalogue" not in node or not (node["libretro"] or node["external"]):
            print(f"core-manifests: {system}: nothing to run it, left out")
            continue
        node = {k: v for k, v in node.items() if v != {}}
        os.makedirs(f"{out}/{space[system]}", exist_ok=True)
        with open(f"{out}/{space[system]}/{system}.json", "w", encoding="utf-8") as fh:
            json.dump(node, fh, indent=2, ensure_ascii=False)
            fh.write("\n")
        count += 1
    print(f"core-manifests: {count} systems")


if __name__ == "__main__":
    if len(sys.argv) != 6:
        sys.exit("usage: core-manifests.py ROUX INTERNAL CORE_ASSIGN_TXT CORE_DIR OUT_DIR")
    main(*sys.argv[1:])
