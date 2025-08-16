cmake_minimum_required(VERSION 3.18.1)

project(juce_audio_android)

# Configure C++ standard
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Android-specific configurations
set(CMAKE_ANDROID_STL_TYPE c++_shared)

# Include the main JUCE native library
add_subdirectory(../native native_build)

# Create Android-specific JNI library
add_library(juce_audio_native_android SHARED
    ../native/android/juce_audio_jni.cpp
)

# Link with the main JUCE native library
target_link_libraries(juce_audio_native_android
    PRIVATE
        juce_audio_native
        android
        log
)

# Set target properties
set_target_properties(juce_audio_native_android PROPERTIES
    LIBRARY_OUTPUT_NAME "juce_audio_native"
    LIBRARY_OUTPUT_DIRECTORY "${CMAKE_LIBRARY_OUTPUT_DIRECTORY}"
)

# Include directories
target_include_directories(juce_audio_native_android
    PRIVATE
        ../native/include
        ${ANDROID_NDK}/sources/android/native_app_glue
)

# Android-specific compile definitions
target_compile_definitions(juce_audio_native_android
    PRIVATE
        ANDROID=1
        JUCE_ANDROID=1
        JUCE_MODULE_AVAILABLE_juce_audio_basics=1
        JUCE_MODULE_AVAILABLE_juce_audio_devices=1
        JUCE_MODULE_AVAILABLE_juce_audio_formats=1
        JUCE_MODULE_AVAILABLE_juce_audio_processors=1
        JUCE_MODULE_AVAILABLE_juce_core=1
        JUCE_MODULE_AVAILABLE_juce_dsp=1
)

# Find and link required Android libraries
find_library(log-lib log)
find_library(android-lib android)
find_library(opensles-lib OpenSLES)

target_link_libraries(juce_audio_native_android
    PRIVATE
        ${log-lib}
        ${android-lib}
        ${opensles-lib}
)

# Compiler flags for optimized builds
if(CMAKE_BUILD_TYPE STREQUAL "Release")
    target_compile_options(juce_audio_native_android PRIVATE
        -O2
        -ffast-math
        -fno-strict-aliasing
    )
    target_compile_definitions(juce_audio_native_android PRIVATE
        NDEBUG=1
    )
else()
    target_compile_options(juce_audio_native_android PRIVATE
        -g
        -O0
    )
    target_compile_definitions(juce_audio_native_android PRIVATE
        DEBUG=1
        _DEBUG=1
    )
endif()

# Enable position independent code
set_target_properties(juce_audio_native_android PROPERTIES
    POSITION_INDEPENDENT_CODE ON
)

# Strip debug symbols in release builds
if(CMAKE_BUILD_TYPE STREQUAL "Release")
    set_target_properties(juce_audio_native_android PROPERTIES
        LINK_FLAGS_RELEASE "-s"
    )
endif() 