#include "hello/hello.hpp"

namespace hello {

std::string_view message() noexcept {
    return "Hello, World!";
}

}  // namespace hello
