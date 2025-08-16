#!/bin/bash

# JUCE Audio Plugin Setup Script
# This script downloads JUCE and sets up the development environment

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
JUCE_VERSION="7.0.12"
JUCE_URL="https://github.com/juce-framework/JUCE.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
NATIVE_DIR="$PROJECT_ROOT/native"
JUCE_DIR="$NATIVE_DIR/juce"

echo -e "${BLUE}🎵 JUCE Audio Plugin Setup${NC}"
echo "=================================="

# Function to print status messages
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if git is installed
check_git() {
    if ! command -v git &> /dev/null; then
        print_error "Git is not installed. Please install Git first."
        exit 1
    fi
}

# Check if cmake is installed
check_cmake() {
    if ! command -v cmake &> /dev/null; then
        print_error "CMake is not installed. Please install CMake 3.18+ first."
        exit 1
    fi
    
    cmake_version=$(cmake --version | head -n1 | cut -d ' ' -f3)
    print_status "Found CMake version: $cmake_version"
}

# Check if Flutter is installed
check_flutter() {
    if ! command -v flutter &> /dev/null; then
        print_error "Flutter is not installed. Please install Flutter first."
        exit 1
    fi
    
    flutter_version=$(flutter --version | head -n1 | cut -d ' ' -f2)
    print_status "Found Flutter version: $flutter_version"
}

# Download and setup JUCE
setup_juce() {
    print_status "Setting up JUCE framework..."
    
    if [ -d "$JUCE_DIR" ]; then
        print_warning "JUCE directory already exists. Removing..."
        rm -rf "$JUCE_DIR"
    fi
    
    print_status "Downloading JUCE $JUCE_VERSION..."
    cd "$NATIVE_DIR"
    git clone --depth 1 --branch "$JUCE_VERSION" "$JUCE_URL" juce
    
    if [ $? -eq 0 ]; then
        print_success "JUCE $JUCE_VERSION downloaded successfully"
    else
        print_error "Failed to download JUCE"
        exit 1
    fi
}

# Setup Flutter dependencies
setup_flutter() {
    print_status "Installing Flutter dependencies..."
    cd "$PROJECT_ROOT"
    flutter pub get
    
    if [ $? -eq 0 ]; then
        print_success "Flutter dependencies installed"
    else
        print_error "Failed to install Flutter dependencies"
        exit 1
    fi
}

# Build native libraries (optional)
build_native() {
    if [ "$1" == "--build" ]; then
        print_status "Building native libraries..."
        
        # Create build directory
        BUILD_DIR="$NATIVE_DIR/build"
        mkdir -p "$BUILD_DIR"
        cd "$BUILD_DIR"
        
        # Configure with CMake
        cmake .. -DCMAKE_BUILD_TYPE=Release
        
        # Build
        cmake --build . --config Release -j$(nproc)
        
        if [ $? -eq 0 ]; then
            print_success "Native libraries built successfully"
        else
            print_error "Failed to build native libraries"
            exit 1
        fi
    fi
}

# Setup Android NDK (if needed)
setup_android() {
    if [ "$1" == "--android" ]; then
        print_status "Checking Android setup..."
        
        if [ -z "$ANDROID_HOME" ]; then
            print_warning "ANDROID_HOME not set. Please install Android SDK."
        else
            print_success "Android SDK found at: $ANDROID_HOME"
        fi
        
        if [ -z "$ANDROID_NDK_ROOT" ] && [ -z "$ANDROID_NDK_HOME" ]; then
            print_warning "Android NDK not found. Please install Android NDK."
        else
            ndk_path="${ANDROID_NDK_ROOT:-$ANDROID_NDK_HOME}"
            print_success "Android NDK found at: $ndk_path"
        fi
    fi
}

# Verify installation
verify_setup() {
    print_status "Verifying setup..."
    
    # Check JUCE
    if [ -f "$JUCE_DIR/CMakeLists.txt" ]; then
        print_success "JUCE framework properly installed"
    else
        print_error "JUCE setup verification failed"
        exit 1
    fi
    
    # Check Flutter analysis
    cd "$PROJECT_ROOT"
    if flutter analyze --no-fatal-infos; then
        print_success "Flutter project analysis passed"
    else
        print_warning "Flutter analysis found issues (non-fatal)"
    fi
}

# Main setup process
main() {
    echo ""
    print_status "Starting setup process..."
    
    # Check prerequisites
    check_git
    check_cmake
    check_flutter
    
    # Create directories
    mkdir -p "$NATIVE_DIR"
    
    # Setup components
    setup_juce
    setup_flutter
    
    # Process command line arguments
    for arg in "$@"; do
        case $arg in
            --build)
                build_native --build
                ;;
            --android)
                setup_android --android
                ;;
        esac
    done
    
    # Verify everything is working
    verify_setup
    
    # Success message
    echo ""
    echo "=================================="
    print_success "Setup completed successfully! 🎉"
    echo ""
    echo "Next steps:"
    echo "1. To build the example app:"
    echo "   cd example && flutter run"
    echo ""
    echo "2. To build native libraries:"
    echo "   ./scripts/setup.sh --build"
    echo ""
    echo "3. To setup Android development:"
    echo "   ./scripts/setup.sh --android"
    echo ""
    echo "4. To run tests:"
    echo "   flutter test"
    echo ""
    print_status "Happy coding! 🎵"
}

# Show help
show_help() {
    echo "JUCE Audio Plugin Setup Script"
    echo ""
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  --build     Build native libraries after setup"
    echo "  --android   Check and setup Android development environment"
    echo "  --help      Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                    # Basic setup"
    echo "  $0 --build           # Setup and build"
    echo "  $0 --android         # Setup with Android checks"
    echo "  $0 --build --android # Full setup"
}

# Handle command line arguments
if [ "$1" == "--help" ] || [ "$1" == "-h" ]; then
    show_help
    exit 0
fi

# Run main setup
main "$@" 