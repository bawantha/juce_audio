cmake_minimum_required(VERSION 3.22)

project(juce_audio_native VERSION 1.0.0)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Add JUCE as a subdirectory
# You'll need to download JUCE and place it in the 'juce' directory
# or use git submodule: git submodule add https://github.com/juce-framework/JUCE.git juce
if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/juce/CMakeLists.txt")
    add_subdirectory(juce)
else()
    message(WARNING "JUCE not found. Please download JUCE framework to ${CMAKE_CURRENT_SOURCE_DIR}/juce")
    # For development, we'll create a dummy target
    add_library(juce_audio_basics INTERFACE)
    add_library(juce_audio_devices INTERFACE)
    add_library(juce_audio_formats INTERFACE)
    add_library(juce_audio_processors INTERFACE)
    add_library(juce_audio_utils INTERFACE)
    add_library(juce_core INTERFACE)
    add_library(juce_dsp INTERFACE)
    
    # Add dummy juce namespace aliases
    add_library(juce::juce_audio_basics ALIAS juce_audio_basics)
    add_library(juce::juce_audio_devices ALIAS juce_audio_devices)
    add_library(juce::juce_audio_formats ALIAS juce_audio_formats)
    add_library(juce::juce_audio_processors ALIAS juce_audio_processors)
    add_library(juce::juce_audio_utils ALIAS juce_audio_utils)
    add_library(juce::juce_core ALIAS juce_core)
    add_library(juce::juce_dsp ALIAS juce_dsp)
endif()

# Define our library
add_library(juce_audio_native SHARED
    src/juce_audio_engine.cpp
)

# Set target properties
set_target_properties(juce_audio_native PROPERTIES
    CXX_STANDARD 17
    CXX_STANDARD_REQUIRED ON
    VERSION ${PROJECT_VERSION}
    SOVERSION 1
)

# Include directories
target_include_directories(juce_audio_native
    PUBLIC 
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
        $<INSTALL_INTERFACE:include>
    PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}/src
)

# Link JUCE libraries
if(TARGET juce::juce_audio_basics)
    target_link_libraries(juce_audio_native
        PRIVATE
            juce::juce_audio_basics
            juce::juce_audio_devices
            juce::juce_audio_formats
            juce::juce_audio_processors
            juce::juce_audio_utils
            juce::juce_core
            juce::juce_dsp
    )
    
    # JUCE compile definitions
    target_compile_definitions(juce_audio_native
        PUBLIC
            JUCE_WEB_BROWSER=0
            JUCE_USE_CURL=0
            JUCE_APPLICATION_NAME_STRING="$<TARGET_PROPERTY:juce_audio_native,JUCE_PRODUCT_NAME>"
            JUCE_APPLICATION_VERSION_STRING="$<TARGET_PROPERTY:juce_audio_native,JUCE_VERSION>"
        PRIVATE
            JUCE_SHARED_CODE=1
            JUCE_GLOBAL_MODULE_SETTINGS_INCLUDED=1
    )
endif()

# Platform-specific configuration
if(ANDROID)
    # Android-specific settings
    target_compile_definitions(juce_audio_native PRIVATE JUCE_ANDROID=1)
    target_link_libraries(juce_audio_native PRIVATE log android)
    
    # Enable position independent code for Android
    set_target_properties(juce_audio_native PROPERTIES POSITION_INDEPENDENT_CODE ON)
    
elseif(IOS)
    # iOS-specific settings
    target_compile_definitions(juce_audio_native PRIVATE JUCE_IOS=1)
    
    # iOS frameworks
    find_library(AUDIO_TOOLBOX AudioToolbox)
    find_library(CORE_AUDIO CoreAudio)
    find_library(CORE_MIDI CoreMIDI)
    find_library(FOUNDATION Foundation)
    find_library(ACCELERATE Accelerate)
    
    target_link_libraries(juce_audio_native PRIVATE
        ${AUDIO_TOOLBOX}
        ${CORE_AUDIO}
        ${CORE_MIDI}
        ${FOUNDATION}
        ${ACCELERATE}
    )
    
    set_target_properties(juce_audio_native PROPERTIES
        FRAMEWORK TRUE
        FRAMEWORK_VERSION A
        MACOSX_FRAMEWORK_IDENTIFIER com.juce.audio
        PUBLIC_HEADER "include/juce_audio_engine.h"
    )
    
elseif(APPLE)
    # macOS-specific settings
    target_compile_definitions(juce_audio_native PRIVATE JUCE_MAC=1)
    
    # macOS frameworks
    find_library(AUDIO_TOOLBOX AudioToolbox)
    find_library(CORE_AUDIO CoreAudio)
    find_library(CORE_MIDI CoreMIDI)
    find_library(FOUNDATION Foundation)
    find_library(ACCELERATE Accelerate)
    find_library(CARBON Carbon)
    find_library(COCOA Cocoa)
    
    target_link_libraries(juce_audio_native PRIVATE
        ${AUDIO_TOOLBOX}
        ${CORE_AUDIO}
        ${CORE_MIDI}
        ${FOUNDATION}
        ${ACCELERATE}
        ${CARBON}
        ${COCOA}
    )
    
elseif(WIN32)
    # Windows-specific settings
    target_compile_definitions(juce_audio_native PRIVATE 
        JUCE_WINDOWS=1
        _CRT_SECURE_NO_WARNINGS
    )
    
    # Windows libraries
    target_link_libraries(juce_audio_native PRIVATE
        winmm
        dsound
        dxguid
        wsock32
        wininet
        version
        ole32
        oleaut32
        imm32
        comdlg32
        shlwapi
        rpcrt4
        uuid
    )
    
else()
    # Linux-specific settings
    target_compile_definitions(juce_audio_native PRIVATE JUCE_LINUX=1)
    
    # Find required packages
    find_package(PkgConfig REQUIRED)
    pkg_check_modules(ALSA REQUIRED alsa)
    pkg_check_modules(FREETYPE2 REQUIRED freetype2)
    pkg_check_modules(X11 REQUIRED x11)
    pkg_check_modules(XEXT REQUIRED xext)
    pkg_check_modules(XINERAMA REQUIRED xinerama)
    
    target_link_libraries(juce_audio_native PRIVATE
        ${ALSA_LIBRARIES}
        ${FREETYPE2_LIBRARIES}
        ${X11_LIBRARIES}
        ${XEXT_LIBRARIES}
        ${XINERAMA_LIBRARIES}
        dl
        pthread
        rt
    )
    
    target_include_directories(juce_audio_native PRIVATE
        ${ALSA_INCLUDE_DIRS}
        ${FREETYPE2_INCLUDE_DIRS}
        ${X11_INCLUDE_DIRS}
        ${XEXT_INCLUDE_DIRS}
        ${XINERAMA_INCLUDE_DIRS}
    )
endif()

# Compiler-specific flags
if(CMAKE_CXX_COMPILER_ID MATCHES "Clang|GNU")
    target_compile_options(juce_audio_native PRIVATE
        -Wall
        -Wextra
        -Wno-unused-parameter
        -fPIC
    )
    
    if(CMAKE_BUILD_TYPE STREQUAL "Debug")
        target_compile_options(juce_audio_native PRIVATE -g -O0)
        target_compile_definitions(juce_audio_native PRIVATE DEBUG=1 _DEBUG=1)
    else()
        target_compile_options(juce_audio_native PRIVATE -O2 -DNDEBUG)
        target_compile_definitions(juce_audio_native PRIVATE NDEBUG=1)
    endif()
    
elseif(MSVC)
    target_compile_options(juce_audio_native PRIVATE
        /W3
        /bigobj
    )
    
    if(CMAKE_BUILD_TYPE STREQUAL "Debug")
        target_compile_options(juce_audio_native PRIVATE /Od /Zi)
        target_compile_definitions(juce_audio_native PRIVATE DEBUG=1 _DEBUG=1)
    else()
        target_compile_options(juce_audio_native PRIVATE /O2)
        target_compile_definitions(juce_audio_native PRIVATE NDEBUG=1)
    endif()
endif()

# Threading support
find_package(Threads REQUIRED)
target_link_libraries(juce_audio_native PRIVATE Threads::Threads)

# Install configuration
include(GNUInstallDirs)

install(TARGETS juce_audio_native
    EXPORT juce_audio_nativeTargets
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
    FRAMEWORK DESTINATION ${CMAKE_INSTALL_LIBDIR}
    PUBLIC_HEADER DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/juce_audio
)

install(DIRECTORY include/
    DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/juce_audio
    FILES_MATCHING PATTERN "*.h"
)

# Export targets
install(EXPORT juce_audio_nativeTargets
    FILE juce_audio_nativeTargets.cmake
    NAMESPACE juce_audio::
    DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/juce_audio_native
)

# Create config file
include(CMakePackageConfigHelpers)

configure_package_config_file(
    "${CMAKE_CURRENT_SOURCE_DIR}/cmake/juce_audio_nativeConfig.cmake.in"
    "${CMAKE_CURRENT_BINARY_DIR}/juce_audio_nativeConfig.cmake"
    INSTALL_DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/juce_audio_native
)

write_basic_package_version_file(
    "${CMAKE_CURRENT_BINARY_DIR}/juce_audio_nativeConfigVersion.cmake"
    VERSION ${PROJECT_VERSION}
    COMPATIBILITY AnyNewerVersion
)

install(FILES
    "${CMAKE_CURRENT_BINARY_DIR}/juce_audio_nativeConfig.cmake"
    "${CMAKE_CURRENT_BINARY_DIR}/juce_audio_nativeConfigVersion.cmake"
    DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/juce_audio_native
)

# Optional: Build tests
option(BUILD_TESTS "Build test suite" OFF)
if(BUILD_TESTS)
    enable_testing()
    add_subdirectory(tests)
endif()

# Optional: Build examples
option(BUILD_EXAMPLES "Build example applications" OFF)
if(BUILD_EXAMPLES)
    add_subdirectory(examples)
endif()

# Print configuration summary
message(STATUS "=== JUCE Audio Native Configuration ===")
message(STATUS "Build type: ${CMAKE_BUILD_TYPE}")
message(STATUS "C++ standard: ${CMAKE_CXX_STANDARD}")
message(STATUS "Platform: ${CMAKE_SYSTEM_NAME}")
message(STATUS "Compiler: ${CMAKE_CXX_COMPILER_ID}")
if(TARGET juce::juce_core)
    message(STATUS "JUCE found: YES")
else()
    message(STATUS "JUCE found: NO")
endif()
message(STATUS "Install prefix: ${CMAKE_INSTALL_PREFIX}")
message(STATUS "======================================") 