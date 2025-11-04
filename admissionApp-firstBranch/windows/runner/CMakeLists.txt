cmake_minimum_required(VERSION 3.14)
project(runner LANGUAGES CXX)

# Define the application target. To change its name, change BINARY_NAME in the
# top-level CMakeLists.txt, not the value here, or `flutter run` will no longer
# work.
#
# Any new source files that you add to the application should be added here.
add_executable(runner WIN32
  "flutter_window.cpp"
  "main.cpp"
  "utils.cpp"
  "win32_window.cpp"
  "runner.exe.manifest.xml"
  # "${FLUTTER_MANAGED_DIR}/generated_plugin_registrant.cc"
  "Runner.rc"
)

# Apply the standard set of build settings. This can be removed for applications
# that need different build settings.
set_target_properties(runner PROPERTIES
  CXX_STANDARD 14
  CXX_STANDARD_REQUIRED YES
  CXX_EXTENSIONS NO
)

# Add preprocessor definitions for the build version.
set(FLUTTER_VERSION "1.0.0") # Define the FLUTTER_VERSION variable
target_compile_definitions(runner PRIVATE "FLUTTER_VERSION=${FLUTTER_VERSION}")

# Disable Windows macros that collide with C++ standard library functions.
target_compile_definitions(runner PRIVATE "NOMINMAX")

# Add dependency libraries and include directories. Add any application-specific
# dependencies here.
target_link_libraries(runner PRIVATE flutter flutter_wrapper_app)
target_link_libraries(runner PRIVATE "dwmapi.lib")

# Add the include directory for Flutter headers
target_include_directories(runner PRIVATE "${CMAKE_SOURCE_DIR}" "${CMAKE_SOURCE_DIR}/flutter" "${CMAKE_SOURCE_DIR}/flutter/ephemeral")

# Run the Flutter tool portions of the build. Ensure the flutter_assemble target exists.
if(TARGET flutter_assemble)
  add_dependencies(runner flutter_assemble)
endif()
