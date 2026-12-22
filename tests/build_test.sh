#!/bin/zsh
# build_test.sh — compile one headless test against the engine + the 7-Zip SDK
# client sources (same list as SDK_SOURCES in CMakeLists.txt).
#
#   tests/build_test.sh test_names            → build/tests/test_names
#   tests/build_test.sh test_names --run      → build and run it (7z.so = deps/7z.so)
#
# Tests take the 7z.so path from $NZ_ENGINE (default deps/7z.so).
set -e
cd "$(dirname "$0")/.."
name="$1"; shift || true
[ -n "$name" ] || { echo "usage: $0 <test_name> [--run]"; exit 2; }
SZ=deps/7zip
SDK=(
  $SZ/C/Alloc.c
  $SZ/CPP/Common/IntToString.cpp $SZ/CPP/Common/MyString.cpp
  $SZ/CPP/Common/MyVector.cpp    $SZ/CPP/Common/NewHandler.cpp
  $SZ/CPP/Common/StringConvert.cpp $SZ/CPP/Common/StringToInt.cpp
  $SZ/CPP/Common/UTFConvert.cpp  $SZ/CPP/Common/Wildcard.cpp
  $SZ/CPP/Common/MyWindows.cpp
  $SZ/CPP/Windows/DLL.cpp        $SZ/CPP/Windows/FileDir.cpp
  $SZ/CPP/Windows/FileFind.cpp   $SZ/CPP/Windows/FileIO.cpp
  $SZ/CPP/Windows/FileName.cpp   $SZ/CPP/Windows/PropVariant.cpp
  $SZ/CPP/Windows/PropVariantConv.cpp $SZ/CPP/Windows/TimeUtils.cpp
  $SZ/CPP/7zip/Common/FileStreams.cpp
)
mkdir -p build/tests
if [ -f "tests/$name.mm" ]; then
  # Objective-C++ test (no engine): links the localizer against Foundation.
  clang++ -std=c++17 -O1 -w -fobjc-arc -I src \
    "tests/$name.mm" src/NextZipLocalizer.mm -framework Foundation \
    -o "build/tests/$name"
else
  clang++ -std=c++17 -O1 -w -I "$SZ/CPP" -I "$SZ" -I src \
    "tests/$name.cpp" src/SevenZipEngine.cpp "${SDK[@]}" -ldl \
    -o "build/tests/$name"
fi
echo "built build/tests/$name"
if [ "$1" = "--run" ]; then
  NZ_ENGINE="${NZ_ENGINE:-$PWD/deps/7z.so}" "build/tests/$name"
fi
