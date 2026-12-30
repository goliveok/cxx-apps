#include "hello/hello.hpp"

#include <cassert>
#include <iostream>

int main() {
    constexpr std::string_view expected = "Hello, World!";
    assert(hello::message() == expected);
    std::cout << "C++ core test OK: " << hello::message()
              << " (__cplusplus=" << __cplusplus << ")\n";
    return 0;
}
