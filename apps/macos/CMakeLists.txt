find_library(COCOA_FRAMEWORK Cocoa REQUIRED)

add_executable(HelloWorldMac MACOSX_BUNDLE
  macos_main.mm
)

# The UI glue is Objective-C++ because AppKit is an Objective-C API.
# All application logic stays in the portable C++ core library.
target_link_libraries(HelloWorldMac PRIVATE hello_core ${COCOA_FRAMEWORK})

target_compile_options(HelloWorldMac PRIVATE
  -fobjc-arc
  -Wall
  -Wextra
)

set_target_properties(HelloWorldMac PROPERTIES
  MACOSX_BUNDLE TRUE
  MACOSX_BUNDLE_INFO_PLIST "${CMAKE_CURRENT_SOURCE_DIR}/Info.plist.in"
  MACOSX_BUNDLE_BUNDLE_NAME "HelloWorldMac"
  MACOSX_BUNDLE_GUI_IDENTIFIER "com.example.cxxapps.helloworld.macos"
  MACOSX_BUNDLE_BUNDLE_VERSION "1.0"
  MACOSX_BUNDLE_SHORT_VERSION_STRING "1.0"
  MACOSX_BUNDLE_COPYRIGHT "C++ Native Apps"
  XCODE_ATTRIBUTE_CODE_SIGN_IDENTITY "-"
  XCODE_ATTRIBUTE_ONLY_ACTIVE_ARCH "YES"
)
