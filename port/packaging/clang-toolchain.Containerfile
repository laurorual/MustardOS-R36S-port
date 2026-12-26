# clang, lld and ThinLTO for the emulators whose PGO profiles are clang's
# (jokubasver's RK3326 builds of Flycast v2.7 and PPSSPP 2.0.2). The target
# side (headers, libstdc++, glibc) is the port's Buildroot SDK.
FROM registry.fedoraproject.org/fedora:43
RUN dnf -y install --setopt=install_weak_deps=False clang lld llvm cmake ninja-build make git patch xz \
    pkgconf-pkg-config python3 perl diffutils findutils file which && dnf clean all
