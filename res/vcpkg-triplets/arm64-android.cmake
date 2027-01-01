# Modified by Yuankong fork (2027-01-01): Windows cross-compile Android ASM compiler flags.
set(VCPKG_TARGET_ARCHITECTURE arm64)
set(VCPKG_CRT_LINKAGE dynamic)
set(VCPKG_LIBRARY_LINKAGE static)
set(VCPKG_CMAKE_SYSTEM_NAME Android)
set(VCPKG_CMAKE_SYSTEM_VERSION 21)
set(VCPKG_MAKE_BUILD_TRIPLET "--host=aarch64-linux-android")
set(VCPKG_CMAKE_CONFIGURE_OPTIONS -DANDROID_ABI=arm64-v8a)
if(CMAKE_HOST_WIN32 AND DEFINED ENV{ANDROID_NDK_HOME})
    list(APPEND VCPKG_CMAKE_CONFIGURE_OPTIONS
        "-DCMAKE_ASM_COMPILER=$ENV{ANDROID_NDK_HOME}/toolchains/llvm/prebuilt/windows-x86_64/bin/clang.exe"
        "-DCMAKE_ASM_COMPILER_TARGET=aarch64-linux-android21"
        "-DCMAKE_ASM_FLAGS=--target=aarch64-linux-android21")
endif()

