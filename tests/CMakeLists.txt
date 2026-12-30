add_executable(hello_test hello_test.cpp)
target_link_libraries(hello_test PRIVATE hello_core)

if(NOT MSVC)
  target_compile_options(hello_test PRIVATE -Wall -Wextra -Wpedantic)
endif()

add_test(NAME hello_core_test COMMAND hello_test)
