cmake_minimum_required(VERSION 3.25)

project(CxxApps VERSION 1.0.0 LANGUAGES CXX OBJCXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_OBJCXX_STANDARD 20)
set(CMAKE_OBJCXX_STANDARD_REQUIRED ON)
set(CMAKE_OBJCXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

add_subdirectory(core)

if(APPLE AND NOT IOS)
  enable_testing()
  add_subdirectory(tests)
  add_subdirectory(apps/macos)
elseif(IOS)
  add_subdirectory(apps/ios)
else()
  message(STATUS "Non-Apple host: only the portable C++ core is built")
endif()
