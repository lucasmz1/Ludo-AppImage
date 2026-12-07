#!/bin/bash

set -eux

REPO1="libretro/ludo"
REPO2="VHSgunzo/sharun"
ARQ1="x11-x86_64"
ARQ2="x86_64"
# Obtém a última versão (com 'v' no prefixo)
VERSION1=$(curl -s "https://api.github.com/repos/$REPO1/releases/latest" | grep '"tag_name":' | cut -d '"' -f 4)

# Remove o 'v' do nome da versão para montar o nome do arquivo
VERSION_CLEAN1=${VERSION1#v}

# Monta os nomes dos arquivos
FILE1="Ludo-Linux-$ARQ1-$VERSION_CLEAN1.tar.gz"
CHECKSUM1="$FILE1.sha256"

# Monta as URLs
BASE_URL1="https://github.com/$REPO1/releases/download/$VERSION1"
URL_BIN1="$BASE_URL1/$FILE1"
URL_SHA1="$BASE_URL1/$CHECKSUM1"

# Baixa os arquivos separadamente
echo "Baixando binário: $URL_BIN1"
wget -c "$URL_BIN1"

echo "Baixando checksum: $URL_SHA1"
wget -c "$URL_SHA1"

tar xvf Ludo*.tar.gz 

mv Ludo*.tar.gz bkp.tar.gz
mv Ludo-Linux-x11-x86_64*.sha256 bkp.sha256

VERSION2=$(curl -s "https://api.github.com/repos/$REPO2/releases/latest" | grep '"tag_name":' | cut -d '"' -f 4)

VERSION_CLEAN2=${VERSION2#v}

FILE2="sharun-$ARQ2"

BASE_URL2="https://github.com/$REPO2/releases/download/$VERSION2"
URL_BIN2="$BASE_URL2/$FILE2"

echo "Baixando binário: $URL_BIN2"
wget -c "$URL_BIN2"

mv sharun-x86_64 sharun && chmod +x sharun && mv sharun ./Ludo-Linux-x11-x86_64* && cd Ludo-Linux-x11-x86_64* && xvfb-run -a ./sharun l -p -v -e -s -k ./ludo \
  	/usr/lib/dri/* \
	/usr/lib/gconv/* \
	/lib/libGL.so* \
	/lib/libm.so* \
	/lib/libc.so* \
	/lib/libGLdispatch.so* \
	/lib/libGLX.so* \
	/lib/libX11.so* \
	/lib/libxcb.so* \
	/lib/libXau.so* \
	/lib/libXdmcp.so* \
	/lib/libbsd.so* \
	/lib/libmd.so* \
	/usr/lib/libopenal.so* \
	/usr/lib/ld-linux-x86-64.so.2 \
	/usr/lib/libm.so.6 \
	/usr/lib/libnss_files.so.2 \
	/usr/lib/libresolv.so.2 \
	/usr/lib/libBrokenLocale.so.1 \
	/usr/lib/libnsl.so.1 \
	/usr/lib/libanl.so.1 \
	/usr/lib/libthread_db.so.1 \
	/usr/lib/libpcprofile.so \
	/usr/lib/libnss_compat.so.2 \
	/usr/lib/libutil.so.1 \
	/usr/lib/libnss_dns.so.2 \
	/usr/lib/libpthread.so.0 \
	/usr/lib/libnss_hesiod.so.2 \
	/usr/lib/librt.so.1 \
	/usr/lib/libmvec.so.1 \
	/usr/lib/libc.so.6 \
	/usr/lib/libmemusage.so \
	/usr/lib/libc_malloc_debug.so.0 \
	/usr/lib/libdl.so.2 \
	/usr/lib/vdpau/* \
	/usr/lib/lib*CL*.so* \
	/usr/lib/libvulkan*.so* \
	/usr/lib/libVkLayer*.so* \
	/usr/lib/libvulkan_* \
	/usr/lib/libvulkan* \
  	/usr/lib/lib*GL*.so* \
	/usr/lib/libXss.so* \
	/usr/lib/alsa-lib/* \
	/usr/lib/pulseaudio/* \
	/usr/lib/pipewire-0.3/* \
	/usr/lib/spa-0.2/*/* || true
./sharun -g && ln sharun AppRun
mv assets ./bin && mv cores ./bin && mv database ./bin
find ${GITHUB_WORKSPACE} -iname 'icon.svg' | xargs -i -t -exec cp {} .
ln -f icon.svg .DirIcon
rm ludo
cat << EOF > .env
SHARUN_WORKING_DIR=\${SHARUN_DIR}/bin
EOF

cat << EOF > Ludo.desktop
[Desktop Entry]
Version=1.0
Type=Application
Name=Ludo
Exec=ludo
Icon=icon
Categories=Game;
Terminal=false
StartupNotify=false
EOF

cd ..
export ARCH=x86_64
export VERSION=$VERSION1
wget -c "https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage" && mv appimagetool-x86_64.AppImage appimagetool && chmod +x appimagetool
find -iname '**ludo**' -type d | xargs -i -t -exec ./appimagetool --appimage-extract-and-run -n {}
