cmake_minimum_required(VERSION 3.15)
set(PROJECT_NAME "permission_handler_windows")
project(${PROJECT_NAME} LANGUAGES CXX)

# This value is used when generating builds using this plugin, so it must
# not be changed
set(PLUGIN_NAME "${PROJECT_NAME}_plugin")

# Upstream downloads nuget.exe from dist.nuget.org and runs
# "nuget install Microsoft.Windows.CppWinRT" to generate the C++/WinRT
# projection headers during configure. That step requires network access, which
# this build environment does not have. The Windows SDK ships the projection
# headers that were generated for its own contract version, so they are used
# directly instead.
if(NOT AICOVE_SDK_CPPWINRT_DIR)
  set(_aicove_sdk_include "")
  if(DEFINED ENV{WindowsSdkDir} AND DEFINED ENV{WindowsSDKVersion})
    file(TO_CMAKE_PATH "$ENV{WindowsSdkDir}Include/$ENV{WindowsSDKVersion}" _aicove_sdk_include)
  endif()
  foreach(_aicove_sdk_root IN ITEMS "${_aicove_sdk_include}" "C:/Program Files (x86)/Windows Kits/10/Include/10.0.26100.0")
    if(EXISTS "${_aicove_sdk_root}/cppwinrt/winrt/base.h")
      set(AICOVE_SDK_CPPWINRT_DIR "${_aicove_sdk_root}/cppwinrt")
      break()
    endif()
  endforeach()
endif()
if(NOT AICOVE_SDK_CPPWINRT_DIR)
  message(FATAL_ERROR "C++/WinRT projection headers were not found in the Windows SDK.")
endif()
message(STATUS "permission_handler_windows: C++/WinRT headers from ${AICOVE_SDK_CPPWINRT_DIR}")
include_directories(BEFORE SYSTEM "${AICOVE_SDK_CPPWINRT_DIR}")

add_library(${PLUGIN_NAME} SHARED
  "include/permission_handler_windows/permission_handler_windows_plugin.h"
  "permission_handler_windows_plugin.cpp"
)
apply_standard_settings(${PLUGIN_NAME})
set_target_properties(${PLUGIN_NAME} PROPERTIES CXX_VISIBILITY_PRESET hidden)
target_compile_features(${PLUGIN_NAME} PRIVATE cxx_std_20)
target_compile_definitions(${PLUGIN_NAME} PRIVATE FLUTTER_PLUGIN_IMPL)
target_include_directories(${PLUGIN_NAME} INTERFACE
  "${CMAKE_CURRENT_SOURCE_DIR}/include")
# C++/WinRT resolves WINRT_IMPL_RoGetActivationFactory and friends through
# /alternatename: linker pragmas, which only take effect when the import library
# that actually exports them is linked. Upstream gets that transitively from the
# unofficial CppWinRT NuGet target; with the SDK headers it has to be explicit.
target_link_libraries(${PLUGIN_NAME} PRIVATE flutter flutter_wrapper_plugin "windowsapp.lib")

# List of absolute paths to libraries that should be bundled with the plugin
set(permission_handler_windows_bundled_libraries
  ""
  PARENT_SCOPE
)
