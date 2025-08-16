# Publishing Guide for JUCE Audio Plugin

This guide covers the complete process for publishing the JUCE Audio Flutter plugin to pub.dev.

## Prerequisites

Before publishing, ensure you have:

### 1. Development Environment
- Flutter 3.24.0+ installed
- Dart SDK 3.3.0+ 
- Git installed and configured
- CMake 3.18+ installed
- Android Studio with NDK r25c+
- Xcode 14+ (for iOS development on macOS)

### 2. Account Setup
- **pub.dev account**: Create account at [pub.dev](https://pub.dev)
- **GitHub account**: For repository hosting
- **Google/Apple Developer accounts**: For platform-specific testing

### 3. JUCE Framework
```bash
# Run setup script to download JUCE
./scripts/setup.sh --build
```

## Pre-Publishing Checklist

### ✅ Code Quality
- [ ] All Dart files properly formatted: `dart format .`
- [ ] No analysis issues: `flutter analyze`
- [ ] All tests passing: `flutter test`
- [ ] Example app builds and runs on both platforms
- [ ] Native libraries compile successfully

### ✅ Documentation
- [ ] README.md is comprehensive and up-to-date
- [ ] API documentation is complete
- [ ] CHANGELOG.md reflects all changes
- [ ] Example code is working and well-documented
- [ ] License file is present

### ✅ Package Configuration
- [ ] `pubspec.yaml` version follows semantic versioning
- [ ] All dependencies are at stable versions
- [ ] Platform support properly declared
- [ ] Repository URL is correct
- [ ] Issue tracker URL is set

### ✅ Native Integration
- [ ] Android CMake build completes successfully
- [ ] iOS podspec validates: `pod lib lint ios/juce_audio.podspec`
- [ ] JNI bindings are working
- [ ] Objective-C++ bridge functions correctly
- [ ] JUCE engine initializes on both platforms

## Publishing Steps

### 1. Version Preparation

Update version numbers in:
```yaml
# pubspec.yaml
version: 1.0.0

# android/build.gradle  
version = "1.0.0"

# ios/juce_audio.podspec
s.version = '1.0.0'
```

### 2. Final Testing

```bash
# Run comprehensive tests
flutter test
flutter analyze
dart format --set-exit-if-changed .

# Test example app
cd example
flutter clean
flutter pub get
flutter build apk
flutter build ios --no-codesign

# Validate package
cd ..
flutter pub publish --dry-run
```

### 3. Create Git Release

```bash
# Commit all changes
git add .
git commit -m "Release v1.0.0"

# Create and push tag
git tag v1.0.0
git push origin main --tags
```

### 4. Publish to pub.dev

```bash
# Publish the package
flutter pub publish
```

Follow the interactive prompts to complete publishing.

## Post-Publishing Tasks

### 1. Verify Publication
- Check package appears on [pub.dev](https://pub.dev/packages/juce_audio)
- Verify documentation is rendered correctly
- Test installation: `flutter pub add juce_audio`

### 2. GitHub Release
- Create release from tag v1.0.0
- Upload build artifacts from CI
- Include comprehensive release notes

### 3. Update Documentation
- Update repository README with pub.dev badge
- Add installation instructions
- Update example projects to use published version

## Version Management

### Semantic Versioning
Follow [semantic versioning](https://semver.org/):
- **MAJOR**: Breaking API changes
- **MINOR**: New features, backward compatible
- **PATCH**: Bug fixes, backward compatible

### Example Versioning
```
1.0.0 - Initial release
1.0.1 - Bug fixes
1.1.0 - New audio effects
2.0.0 - Breaking API changes
```

## CI/CD Integration

The GitHub Actions workflow automatically:
- Runs tests and analysis
- Builds native libraries
- Publishes to pub.dev on tagged releases
- Creates GitHub releases with artifacts

### Required Secrets
Configure in GitHub repository settings:
```
PUB_CREDENTIALS - pub.dev authentication token
```

## Troubleshooting

### Common Issues

**"Package validation failed"**
```bash
# Check all files are included
flutter pub publish --dry-run

# Verify pubspec.yaml format
dart pub deps
```

**"Native library not found"**
```bash
# Ensure JUCE is downloaded
./scripts/setup.sh --build

# Check CMake configuration
cd native && cmake . -B build
```

**"iOS build fails"**
```bash
# Validate podspec
pod lib lint ios/juce_audio.podspec --allow-warnings

# Check Xcode project
cd example/ios && xcodebuild -workspace Runner.xcworkspace -list
```

### Getting Help

1. **GitHub Issues**: Report bugs and request features
2. **pub.dev Page**: Check package health and popularity
3. **Flutter Community**: Discord, Reddit, Stack Overflow
4. **JUCE Forum**: For JUCE-specific questions

## Maintenance

### Regular Updates
- Monitor JUCE releases for updates
- Update Flutter/Dart SDK compatibility
- Address deprecation warnings
- Security vulnerability patches

### Community Engagement
- Respond to GitHub issues promptly
- Review and merge community PRs
- Update examples with user feedback
- Maintain comprehensive documentation

---

## Quick Commands Reference

```bash
# Setup development environment
./scripts/setup.sh --build --android

# Run all checks
flutter analyze && flutter test && dart format --set-exit-if-changed .

# Test package publication
flutter pub publish --dry-run

# Publish to pub.dev
flutter pub publish

# Create release
git tag v1.0.0 && git push origin v1.0.0
```

For detailed development instructions, see [README.md](README.md).
For changelog history, see [CHANGELOG.md](CHANGELOG.md). 