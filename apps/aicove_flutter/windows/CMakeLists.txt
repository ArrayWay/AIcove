# Project-level configuration.
cmake_minimum_required(VERSION 3.14)
project(aicove_flutter LANGUAGES CXX)

# The name of the executable created for the application. Change this to change
# the on-disk name of your application.
set(BINARY_NAME "aicove_flutter")

# Explicitly opt in to modern CMake behaviors to avoid warnings with recent
# versions of CMake.
cmake_policy(VERSION 3.14...3.25)

# Define build configuration option.
get_property(IS_MULTICONFIG GLOBAL PROPERTY GENERATOR_IS_MULTI_CONFIG)
if(IS_MULTICONFIG)
  set(CMAKE_CONFIGURATION_TYPES "Debug;Profile;Release"
    CACHE STRING "" FORCE)
else()
  if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    set(CMAKE_BUILD_TYPE "Debug" CACHE
      STRING "Flutter build mode" FORCE)
    set_property(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS
      "Debug" "Profile" "Release")
  endif()
endif()
# Define settings for the Profile build mode.
set(CMAKE_EXE_LINKER_FLAGS_PROFILE "${CMAKE_EXE_LINKER_FLAGS_RELEASE}")
set(CMAKE_SHARED_LINKER_FLAGS_PROFILE "${CMAKE_SHARED_LINKER_FLAGS_RELEASE}")
set(CMAKE_C_FLAGS_PROFILE "${CMAKE_C_FLAGS_RELEASE}")
set(CMAKE_CXX_FLAGS_PROFILE "${CMAKE_CXX_FLAGS_RELEASE}")

# Force the static MSVC runtime for every target, including plugins that
# declare their own targets (sqlite3_flutter_libs) or reset flags via project().
# The build environment provides static CRT libraries only.
if(MSVC)
  set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded" CACHE STRING "" FORCE)
  add_compile_options("$<$<COMPILE_LANGUAGE:C>:/MT>" "$<$<COMPILE_LANGUAGE:CXX>:/MT>")
  add_link_options("$<$<LINK_LANGUAGE:C>:/nodefaultlib:msvcrt>" "$<$<LINK_LANGUAGE:CXX>:/nodefaultlib:msvcrt>")
endif()

# clang-cl treats every C++11/14 construct as a "C++98 compatibility" diagnostic
# at /W4 and /WX turns those into errors in Flutter's own cpp_client_wrapper
# headers. Those diagnostics have no value for this project, disable them.
if(CMAKE_CXX_COMPILER_ID STREQUAL "Clang")
  add_compile_options(-Wno-c++98-compat -Wno-c++98-compat-pedantic)
endif()

# The jni plugin probes for a JDK and links jvm.lib on non-Android targets.
# In a cross-compiling configuration (our Clang toolchain file) it also passes
# "-Wl,--allow-shlib-undefined", which lld-link rejects, so it is stripped here.
# JAVA_HOME points at the local JDK that provides jvm.lib and jni.h.
if(WIN32 AND NOT ANDROID)
  string(REPLACE "-Wl,--allow-shlib-undefined" "" CMAKE_SHARED_LINKER_FLAGS "${CMAKE_SHARED_LINKER_FLAGS}")
  string(REPLACE "-Wl,--allow-shlib-undefined" "" CMAKE_EXE_LINKER_FLAGS "${CMAKE_EXE_LINKER_FLAGS}")
  if(DEFINED ENV{JAVA_HOME})
    file(TO_CMAKE_PATH "$ENV{JAVA_HOME}" _AICOVE_JAVA_HOME)
    set(JAVA_HOME "${_AICOVE_JAVA_HOME}" CACHE PATH "" FORCE)
    list(APPEND CMAKE_PREFIX_PATH "${_AICOVE_JAVA_HOME}")
    # The plugin forces JAVA_INCLUDE_PATH to its bundled third_party directory,
    # which lacks jni_md.h. Add the real JDK headers for every target as well.
    include_directories("${_AICOVE_JAVA_HOME}/include")
    include_directories("${_AICOVE_JAVA_HOME}/include/win32")
    set(JAVA_INCLUDE_PATH "${_AICOVE_JAVA_HOME}/include" CACHE PATH "" FORCE)
    set(JAVA_INCLUDE_PATH2 "${_AICOVE_JAVA_HOME}/include/win32" CACHE PATH "" FORCE)
  endif()
endif()

# Use Unicode for all projects.
add_definitions(-DUNICODE -D_UNICODE)

# Visual Studio 2026 turns the deprecated <experimental/coroutine> used by some
# Windows plugins (just_audio_windows, permission_handler_windows) into a hard
# error unless silenced.
add_definitions(-D_SILENCE_EXPERIMENTAL_COROUTINE_DEPRECATION_WARNINGS)

# Compilation settings that should be applied to most targets.
#
# Be cautious about adding new options here, as plugins use this function by
# default. In most cases, you should add new options to specific targets instead
# of modifying this function.
function(APPLY_STANDARD_SETTINGS TARGET)
  target_compile_features(${TARGET} PUBLIC cxx_std_17)
  # clang-cl surfaces many extra warnings in third-party plugin sources, so
  # warnings are not promoted to errors here.
  target_compile_options(${TARGET} PRIVATE /W4 /wd4100)
  target_compile_options(${TARGET} PRIVATE /EHsc)
  target_compile_definitions(${TARGET} PRIVATE "_HAS_EXCEPTIONS=0")
  target_compile_definitions(${TARGET} PRIVATE "$<$<CONFIG:Debug>:_DEBUG>")
endfunction()

# Flutter library and tool build rules.
set(FLUTTER_MANAGED_DIR "${CMAKE_CURRENT_SOURCE_DIR}/flutter")
add_subdirectory(${FLUTTER_MANAGED_DIR})

# Application build; see runner/CMakeLists.txt.
add_subdirectory("runner")


# Generated plugin build rules, which manage building the plugins and adding
# them to the application.
include(flutter/generated_plugins.cmake)


# The jni plugin only links the JVM library on non-cross-compiling builds, so an
# explicit toolchain file leaves JNI_CreateJavaVM unresolved. It also passes a
# gcc-style "-Wl,--allow-shlib-undefined" that lld-link rejects. Fix both here,
# after the plugin targets exist.
if(WIN32 AND NOT ANDROID AND TARGET jni AND DEFINED ENV{JAVA_HOME})
  file(TO_CMAKE_PATH "$ENV{JAVA_HOME}" _AICOVE_JAVA_HOME)
  # The jni plugin uses the plain (non-keyword) signature of
  # target_link_libraries, so the plain signature must be used here as well.
  target_link_libraries(jni "${_AICOVE_JAVA_HOME}/lib/jvm.lib")
  get_target_property(_aicove_jni_link_flags jni LINK_FLAGS)
  if(_aicove_jni_link_flags)
    string(REPLACE "-Wl,--allow-shlib-undefined" "" _aicove_jni_link_flags "${_aicove_jni_link_flags}")
    set_target_properties(jni PROPERTIES LINK_FLAGS "${_aicove_jni_link_flags}")
  endif()
endif()


# === Installation ===
# Support files are copied into place next to the executable, so that it can
# run in place. This is done instead of making a separate bundle (as on Linux)
# so that building and running from within Visual Studio will work.
set(BUILD_BUNDLE_DIR "$<TARGET_FILE_DIR:${BINARY_NAME}>")
# Make the "install" step default, as it's required to run.
set(CMAKE_VS_INCLUDE_INSTALL_TO_DEFAULT_BUILD 1)
if(CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT)
  set(CMAKE_INSTALL_PREFIX "${BUILD_BUNDLE_DIR}" CACHE PATH "..." FORCE)
endif()

set(INSTALL_BUNDLE_DATA_DIR "${CMAKE_INSTALL_PREFIX}/data")
set(INSTALL_BUNDLE_LIB_DIR "${CMAKE_INSTALL_PREFIX}")

install(TARGETS ${BINARY_NAME} RUNTIME DESTINATION "${CMAKE_INSTALL_PREFIX}"
  COMPONENT Runtime)

install(FILES "${FLUTTER_ICU_DATA_FILE}" DESTINATION "${INSTALL_BUNDLE_DATA_DIR}"
  COMPONENT Runtime)

install(FILES "${FLUTTER_LIBRARY}" DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
  COMPONENT Runtime)

if(PLUGIN_BUNDLED_LIBRARIES)
  install(FILES "${PLUGIN_BUNDLED_LIBRARIES}"
    DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
    COMPONENT Runtime)
endif()

# Copy the native assets provided by the build.dart from all packages.
set(NATIVE_ASSETS_DIR "${PROJECT_BUILD_DIR}native_assets/windows/")
install(DIRECTORY "${NATIVE_ASSETS_DIR}"
   DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
   COMPONENT Runtime)

# Fully re-copy the assets directory on each build to avoid having stale files
# from a previous install.
set(FLUTTER_ASSET_DIR_NAME "flutter_assets")
install(CODE "
  file(REMOVE_RECURSE \"${INSTALL_BUNDLE_DATA_DIR}/${FLUTTER_ASSET_DIR_NAME}\")
  " COMPONENT Runtime)
install(DIRECTORY "${PROJECT_BUILD_DIR}/${FLUTTER_ASSET_DIR_NAME}"
  DESTINATION "${INSTALL_BUNDLE_DATA_DIR}" COMPONENT Runtime)

# Install the AOT library on non-Debug builds only.
install(FILES "${AOT_LIBRARY}" DESTINATION "${INSTALL_BUNDLE_DATA_DIR}"
  CONFIGURATIONS Profile;Release
  COMPONENT Runtime)
