#!/usr/bin/env bash
# Builds the Open CASCADE Technology 7.9.3 shared libraries used in 3DevGen Viewer for Android.
# The library sources are unmodified: OCCT-7.9.3-source.tar.gz (tag V7_9_3).
# Needs Android NDK 28.2.13676358 and CMake 3.31.6 from the Android SDK.
# Usage: ANDROID_SDK=/path/to/sdk ./build-occt-android.sh <arm64-v8a|x86_64> <source dir> <install dir>
set -euo pipefail
ABI="$1"
SOURCE="$2"
INSTALL="$3"
BUILD="$PWD/build-occt-$ABI"
NDK="$ANDROID_SDK/ndk/28.2.13676358"
CMAKE_BIN="$ANDROID_SDK/cmake/3.31.6/bin"

"$CMAKE_BIN/cmake" -G Ninja -S "$SOURCE" -B "$BUILD" \
  -DCMAKE_MAKE_PROGRAM="$CMAKE_BIN/ninja" \
  -DCMAKE_TOOLCHAIN_FILE="$NDK/build/cmake/android.toolchain.cmake" \
  -DANDROID_ABI="$ABI" -DANDROID_PLATFORM=android-26 -DANDROID_STL=c++_shared \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_CXX_FLAGS="-ffunction-sections -fdata-sections" \
  -DCMAKE_SHARED_LINKER_FLAGS="-Wl,--gc-sections -Wl,-z,max-page-size=16384" \
  -DINSTALL_DIR="$INSTALL" \
  -DBUILD_LIBRARY_TYPE=Shared \
  -DBUILD_MODULE_FoundationClasses=ON -DBUILD_MODULE_ModelingData=ON -DBUILD_MODULE_ModelingAlgorithms=ON \
  -DBUILD_MODULE_Visualization=OFF -DBUILD_MODULE_ApplicationFramework=OFF -DBUILD_MODULE_DataExchange=OFF \
  -DBUILD_MODULE_DETools=OFF -DBUILD_MODULE_Draw=OFF \
  -DBUILD_ADDITIONAL_TOOLKITS="TKService;TKV3d;TKCDF;TKLCAF;TKCAF;TKVCAF;TKDE;TKXSBase;TKXCAF;TKDESTEP;TKDEIGES" \
  -DUSE_FREETYPE=OFF -DUSE_TK=OFF -DUSE_TCL=OFF -DUSE_OPENGL=OFF -DUSE_GLES2=OFF -DUSE_XLIB=OFF \
  -DUSE_FREEIMAGE=OFF -DUSE_FFMPEG=OFF -DUSE_OPENVR=OFF -DUSE_RAPIDJSON=OFF -DUSE_DRACO=OFF -DUSE_TBB=OFF -DUSE_VTK=OFF \
  -DBUILD_DOC_Overview=OFF -DBUILD_SAMPLES_QT=OFF -DBUILD_Inspector=OFF -DBUILD_ENABLE_FPE_SIGNAL_HANDLER=OFF
"$CMAKE_BIN/cmake" --build "$BUILD" --parallel
"$CMAKE_BIN/cmake" --install "$BUILD" --strip
