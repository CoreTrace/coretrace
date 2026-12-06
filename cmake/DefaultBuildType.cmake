# SPDX-License-Identifier: Apache-2.0
#
# A single-config generator (Makefiles, Ninja) given no build type compiles without optimization,
# and the stack analyzer then runs several times slower. Such a build is Release, the build type
# of the release archives. Include this right after project(), which records the empty build
# type, and before the analyzers are fetched, so that they are built with it. A multi-config
# generator picks the configuration at build time and gets none.
get_property(coretrace_multi_config GLOBAL PROPERTY GENERATOR_IS_MULTI_CONFIG)
if (NOT coretrace_multi_config AND NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Release CACHE STRING
        "Build type: Release by default, or Debug, RelWithDebInfo, MinSizeRel" FORCE)
    message(STATUS "No build type given: building Release")
endif()
