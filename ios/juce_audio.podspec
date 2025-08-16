#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint juce_audio.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'juce_audio'
  s.version          = '1.0.0'
  s.summary          = 'Comprehensive Flutter plugin for JUCE audio framework'
  s.description      = <<-DESC
A comprehensive Flutter plugin that integrates the JUCE C++ audio framework,
providing cross-platform audio processing, synthesis, effects, MIDI support,
and audio visualization capabilities for Flutter applications.
                       DESC
  s.homepage         = 'https://github.com/your-username/juce_audio'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Name' => 'your.email@example.com' }
  
  # Flutter and platform support
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.public_header_files = 'Classes/**/*.h'
  
  # iOS deployment target
  s.ios.deployment_target = '11.0'
  
  # Flutter framework dependency
  s.dependency 'Flutter'
  
  # iOS system frameworks required by JUCE
  s.frameworks = [
    'Foundation',
    'AudioToolbox',
    'CoreAudio',
    'CoreMIDI',
    'Accelerate',
    'AVFoundation',
    'Security'
  ]
  
  # Compiler settings for JUCE
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386',
    'GCC_C_LANGUAGE_STANDARD' => 'c11',
    'CLANG_CXX_LANGUAGE_STANDARD' => 'c++17',
    'CLANG_CXX_LIBRARY' => 'libc++',
    'OTHER_CPLUSPLUSFLAGS' => [
      '-DJUCE_IOS=1',
      '-DJUCE_MODULE_AVAILABLE_juce_audio_basics=1',
      '-DJUCE_MODULE_AVAILABLE_juce_audio_devices=1',
      '-DJUCE_MODULE_AVAILABLE_juce_audio_formats=1',
      '-DJUCE_MODULE_AVAILABLE_juce_audio_processors=1',
      '-DJUCE_MODULE_AVAILABLE_juce_core=1',
      '-DJUCE_MODULE_AVAILABLE_juce_dsp=1',
      '-DJUCE_WEB_BROWSER=0',
      '-DJUCE_USE_CURL=0',
      '-DJUCE_DISABLE_JUCE_VERSION_PRINTING=1'
    ].join(' '),
    'HEADER_SEARCH_PATHS' => [
      '"$(PODS_TARGET_SRCROOT)/../native/include"',
      '"$(PODS_TARGET_SRCROOT)/../native/juce/modules"',
      '"$(PODS_ROOT)/../native/include"'
    ].join(' ')
  }
  
  # Build script for native JUCE compilation
  s.script_phase = {
    :name => 'Build JUCE Native Library',
    :script => <<-SCRIPT
set -e

echo "Building JUCE native library for iOS..."

# Paths
PLUGIN_ROOT="${PODS_TARGET_SRCROOT}/.."
NATIVE_DIR="${PLUGIN_ROOT}/native"
JUCE_DIR="${NATIVE_DIR}/juce"
BUILD_DIR="${NATIVE_DIR}/build/ios"

# Create build directory
mkdir -p "${BUILD_DIR}"
cd "${BUILD_DIR}"

# Check if JUCE exists
if [ ! -d "${JUCE_DIR}" ]; then
    echo "JUCE not found. Downloading..."
    cd "${NATIVE_DIR}"
    git clone --depth 1 --branch 7.0.12 https://github.com/juce-framework/JUCE.git juce
    cd "${BUILD_DIR}"
fi

# Configure CMake for iOS
cmake "${NATIVE_DIR}" \\
  -G Xcode \\
  -DCMAKE_SYSTEM_NAME=iOS \\
  -DCMAKE_OSX_DEPLOYMENT_TARGET=11.0 \\
  -DCMAKE_OSX_ARCHITECTURES="arm64;x86_64" \\
  -DCMAKE_XCODE_ATTRIBUTE_ONLY_ACTIVE_ARCH=NO \\
  -DCMAKE_BUILD_TYPE=Release \\
  -DIOS=ON

# Build the library
cmake --build . --config Release

echo "JUCE native library build completed"
SCRIPT
  }
  
  # Pre-compiled vendored library (if build artifacts exist)
  s.vendored_libraries = '../native/build/libjuce_audio_native.dylib'
  
  # Ensure the library is available
  s.prepare_command = <<-CMD
echo "Preparing JUCE Audio plugin for iOS..."

# Check if native library exists, if not, we'll build it during pod install
NATIVE_LIB="../native/build/ios/Release-iphoneos/libjuce_audio_native.a"
if [ ! -f "${NATIVE_LIB}" ]; then
    echo "Native library not found, will be built during installation"
fi
CMD
  
  # Swift version (even though we're using Objective-C++)
  s.swift_version = '5.0'
end
