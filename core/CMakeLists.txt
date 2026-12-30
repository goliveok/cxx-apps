add_library(hello_core STATIC
  src/hello.cpp
)

target_include_directories(hello_core PUBLIC
  "${CMAKE_CURRENT_SOURCE_DIR}/include"
)

target_compile_features(hello_core PUBLIC cxx_std_20)

if(NOT MSVC)
  target_compile_options(hello_core PRIVATE -Wall -Wextra -Wpedantic)
endif()
