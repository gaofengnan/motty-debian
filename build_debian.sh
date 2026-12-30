#!/bin/bash
# Build the motty binary packages (.deb), one per architecture for every suite,
# from upstream's own release .debs.
#
# Upstream's .deb (motty_<ver>_<arch>.deb) carries the binary (byte-identical
# to the tarball's), the .desktop entry, hicolor icons at four sizes and a
# shared-mime-info file. The binary is a pure-Go (purego) executable: it links
# only libc/libdl/libpthread, with unversioned symbols, and dlopen()s GTK 3,
# Cairo, Pango, fontconfig, libxcb, Vulkan and friends at run time, so one
# package per architecture installs on every suite.
#
# The binary moves to /usr/lib/motty/motty, with /usr/bin/motty a symlink to
# it. Motty's updater resolves symlinks and only replaces a dpkg-owned
# /usr/bin/motty (by running `pkexec dpkg --install` on upstream's .deb); any
# other path under /usr is a "system-wide" install that it leaves to the
# package manager. That keeps upstream's updater from replacing this package.
#
# Produces: motty_<ver>-<build>~griffo_<arch>.deb
#
# Usage: ./build_debian.sh <motty_version> <build_version> [amd64|arm64|all]
set -euo pipefail

motty_VERSION="${1:-}"
BUILD_VERSION="${2:-}"
ARCH="${3:-all}"

if [ -z "$motty_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <motty_version> <build_version> [architecture]" >&2
    echo "Example: $0 0.5.19 1 all" >&2
    echo "Supported architectures: amd64, arm64, all" >&2
    exit 1
fi

build_architecture() {
    local build_arch=$1 dir f
    case "$build_arch" in
        amd64|arm64) ;;
        *) echo "❌ Unsupported architecture: $build_arch (motty-debian ships amd64 and arm64)" >&2; return 1 ;;
    esac
    dir="motty-linux-${build_arch}"

    echo "Building for architecture: $build_arch"
    rm -rf "$dir" "$dir.deb"
    if ! wget -q "https://github.com/t8y2/motty/releases/download/v${motty_VERSION}/motty_${motty_VERSION}_${build_arch}.deb" -O "$dir.deb"; then
        echo "❌ Failed to download motty_${motty_VERSION}_${build_arch}.deb" >&2
        return 1
    fi
    dpkg-deb -x "$dir.deb" "$dir"
    rm -f "$dir.deb"
    for f in usr/bin/motty usr/share/applications/dev.motty.app.desktop usr/share/mime/packages/dev.motty.app.xml \
             usr/share/icons/hicolor/48x48/apps/motty.png usr/share/icons/hicolor/64x64/apps/motty.png \
             usr/share/icons/hicolor/128x128/apps/motty.png usr/share/icons/hicolor/256x256/apps/motty.png; do
        if [ ! -f "$dir/$f" ]; then
            echo "❌ Unexpected package layout: $f not found in motty_${motty_VERSION}_${build_arch}.deb" >&2
            return 1
        fi
    done
    # The binary goes to /usr/lib/motty, out of the updater's reach (see above)
    mkdir -p "$dir/usr/lib/motty"
    mv "$dir/usr/bin/motty" "$dir/usr/lib/motty/motty"
    ln -s ../lib/motty/motty "$dir/usr/bin/motty"
    rm -rf "$dir/usr/share/doc"

    # One package for every suite; ~griffo keeps it above upstream's own
    # <ver> (no revision) and below a distro's <ver>-<build>.
    FULL_VERSION="${motty_VERSION}-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    docker build . -t "motty-$build_arch" \
        --build-arg motty_VERSION="$motty_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg MOTTY_RELEASE="$dir"

    id="$(docker create "motty-$build_arch")"
    docker cp "$id:/motty_$FULL_VERSION.deb" - > "./motty_$FULL_VERSION.deb"
    docker rm "$id" > /dev/null
    # docker cp streams a tar; unpacking it leaves the real .deb in place (trap 5)
    tar -xf "./motty_$FULL_VERSION.deb"

    rm -rf "$dir"
    echo "✅ Successfully built for $build_arch"
}

if [ "$ARCH" = "all" ]; then
    # Upstream publishes Linux .debs for amd64 and arm64.
    for build_arch in amd64 arm64; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="
        build_architecture "$build_arch"
        echo ""
    done
    echo "🎉 All architectures built successfully!"
    ls -la motty_*.deb
else
    build_architecture "$ARCH"
fi
