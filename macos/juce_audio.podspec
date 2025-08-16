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
  
  # macOS deployment target
  s.osx.deployment_target = '10.11'
  
  # Flutter framework dependency
  s.dependency 'FlutterMacOS'
  
  # macOS system frameworks required by JUCE
  s.frameworks = [
    'Foundation',
    'AudioToolbox',
    'CoreAudio',
    'CoreMIDI',
    'Accelerate',
    'AVFoundation',
    'Security',
    'Carbon',
    'Cocoa'
  ]
  
  # Compiler settings for JUCE
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'GCC_C_LANGUAGE_STANDARD' => 'c11',
    'CLANG_CXX_LANGUAGE_STANDARD' => 'c++17',
    'CLANG_CXX_LIBRARY' => 'libc++',
    'OTHER_CPLUSPLUSFLAGS' => [
      '-DJUCE_MAC=1',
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
      '"$(PODS_TARGET_SRCROOT)/../native/juce/modules"'
    ].join(' ')
  }
  
  # Pre-compiled vendored library
  s.vendored_libraries = '../native/build/libjuce_audio_native.dylib'
  
  # Swift version
  s.swift_version = '5.0'
end 