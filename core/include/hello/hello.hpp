#pragma once

#include <string_view>

namespace hello {

// Pure C++20 message shared by the macOS app, the iOS app and the unit test.
[[nodiscard]] std::string_view message() noexcept;

}  // namespace hello
