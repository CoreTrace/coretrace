#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
#
# cmake/DefaultBuildType.cmake, included right after project() as CoreTrace's CMakeLists.txt does:
# a single-config generator (Makefiles, Ninja) given no build type builds Release, the build type
# of the release archives, instead of compiling without optimization. A build type given on the
# command line is kept, and a multi-config generator, which picks one at build time, gets none.
# Usage: default-build-type-test.sh [cmake]
set -u

cmake=${1:-cmake}
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failures=0

# Enabling C++ makes project() record an empty build type in the cache, as it does for CoreTrace.
mkdir "$work/src"
cat > "$work/src/CMakeLists.txt" <<EOF
cmake_minimum_required(VERSION 3.28)
project(default_build_type LANGUAGES CXX)
include("$here/../cmake/DefaultBuildType.cmake")
EOF

# The build type that a fresh configuration records in its cache.
build_type() {
    build=$work/$1
    shift
    if ! "$cmake" -S "$work/src" -B "$build" "$@" > "$build.log" 2>&1; then
        sed 's/^/    /' "$build.log" >&2
        echo "(configuration failed)"
        return
    fi
    sed -n 's/^CMAKE_BUILD_TYPE:[A-Z]*=//p' "$build/CMakeCache.txt"
}

expect() {
    if [ "$1" = "$2" ]; then
        echo "[PASS] $3"
    else
        echo "[FAIL] $3: expected '$2', got '$1'"
        failures=$((failures + 1))
    fi
}

expect "$(build_type unset -G 'Unix Makefiles')" Release \
    "a single-config generator given no build type builds Release"
expect "$(build_type debug -G 'Unix Makefiles' -DCMAKE_BUILD_TYPE=Debug)" Debug \
    "a build type given on the command line is kept"
if command -v ninja > /dev/null 2>&1; then
    expect "$(build_type multi -G 'Ninja Multi-Config')" "" \
        "a multi-config generator gets no build type"
else
    echo "[SKIP] a multi-config generator gets no build type: ninja is not installed"
fi

[ "$failures" -eq 0 ]
