#!/bin/bash

set -e

readonly RUNELITE_LAUNCHER_TAG="2.8.1"
readonly RUNELITE_LAUNCHER_SHA256="1c76895806c0c9cce9b114bc40098347989a4aeaca6bd5668d68c2501f8fd8b7"

umask 022

source util.sh

rm -rf build/linux-x64
mkdir -p build/linux-x64

if [[ ! -f build/RuneLite.AppImage ]]; then
    curl --fail --location --output build/RuneLite.AppImage \
        "https://github.com/runelite/launcher/releases/download/${RUNELITE_LAUNCHER_TAG}/RuneLite.AppImage"
fi

echo "$RUNELITE_LAUNCHER_SHA256  build/RuneLite.AppImage" | sha256sum --check
chmod +x build/RuneLite.AppImage

rm -rf build/squashfs-root

pushd build
./RuneLite.AppImage --appimage-extract
popd

# Note: Host umask may have checked out this directory with g/o permissions blank
chmod -R u=rwX,go=rX appimage

cp build/squashfs-root/RuneLite build/linux-x64/
cp build/squashfs-root/RuneLite.jar build/linux-x64/
cp native/config.json build/linux-x64/config.json
cp build/squashfs-root/runelite.desktop build/linux-x64/
cp appimage/runelite.png build/linux-x64/
mkdir -p build/linux-x64/usr/share/icons/hicolor/128x128/apps/
cp appimage/runelite.png build/linux-x64/usr/share/icons/hicolor/128x128/apps/

download_jre LINUX_AMD64 linux64_jre.tar.gz build/linux-x64/jre

pushd build/linux-x64/
# Symlink AppRun -> RuneLite
ln -s RuneLite AppRun

# Ensure RuneLite is executable to all users
chmod 755 RuneLite
popd

curl -z appimagetool-x86_64.AppImage -o appimagetool-x86_64.AppImage -L https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage
curl -z runtime-x86_64 -o runtime-x86_64 -L https://github.com/AppImage/type2-runtime/releases/download/continuous/runtime-x86_64

chmod +x appimagetool-x86_64.AppImage

./appimagetool-x86_64.AppImage \
	--runtime-file runtime-x86_64 \
	build/linux-x64/ \
	RuneLite.AppImage

./RuneLite.AppImage --help
