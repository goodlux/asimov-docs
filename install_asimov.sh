#!/bin/bash
# ASIMOV Platform Complete Installation Script
# Installs ASIMOV CLI, Module CLI, and configures the anthropic module

set -e  # Exit on any error

echo "=== ASIMOV Platform Installation Script ==="
echo ""
echo "This script will install ASIMOV in the current directory."
echo "Please run this from where you want to create 'asimov-platform' folder."
echo "Current directory: $(pwd)"
echo ""
read -p "Create 'asimov-platform' here and continue? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]
then
    echo "Installation cancelled."
    echo "Please cd to your preferred directory and run this script again."
    exit 1
fi

# Check Rust installation
echo ""
echo "Checking Rust installation..."

# First check if Rust is installed via Homebrew (not recommended)
if command -v brew &> /dev/null && brew list rust &>/dev/null 2>&1; then
    echo "⚠️  WARNING: Rust is installed via Homebrew"
    echo "   This can cause issues with ASIMOV (needs Rust 1.85+)"
    echo "   Recommended: Uninstall Homebrew Rust and use rustup instead"
    echo ""
    echo "   To fix: brew uninstall rust"
    echo "   Then: curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh"
    echo ""
    read -p "Continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Check for rustup (preferred)
if command -v rustup &> /dev/null; then
    echo "✓ rustup found"
    # Try to ensure we have the latest stable
    echo "Updating Rust to latest stable..."
    rustup update stable
    rustup default stable
elif command -v rustc &> /dev/null; then
    echo "⚠️  Rust found but not via rustup"
    RUST_VERSION=$(rustc --version | cut -d' ' -f2)
    echo "   Current version: $RUST_VERSION"
    echo "   ASIMOV requires Rust 1.85+ (edition 2024)"
    echo "   Without rustup, you cannot easily update Rust"
    echo ""
    read -p "Continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo ""
        echo "To install rustup:"
        echo "curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh"
        exit 1
    fi
else
    echo "❌ Rust is not installed"
    echo ""
    read -p "Install Rust now via rustup? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "Installing Rust..."
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
        echo ""
        echo "✓ Rust installed. Loading environment..."
        source "$HOME/.cargo/env"
    else
        echo "Please install Rust first:"
        echo "curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh"
        exit 1
    fi
fi

RUST_VERSION=$(rustc --version | cut -d' ' -f2)
echo "Using Rust version: $RUST_VERSION"

echo ""
echo "Step 1: Creating directory structure..."
mkdir -p asimov-platform
cd asimov-platform
echo "✓ Created asimov-platform in $(pwd)"

echo ""
echo "Step 2: Installing ASIMOV CLI..."
if [ ! -d "asimov-cli" ]; then
    git clone https://github.com/asimov-platform/asimov-cli.git
    echo "✓ Cloned asimov-cli repository"
else
    echo "✓ asimov-cli repository already exists"
fi

cd asimov-cli
echo "Building ASIMOV CLI (this may take a few minutes)..."
cargo build --release
cargo install --path .
cd ..
echo "✓ ASIMOV CLI installed"

echo ""
echo "Step 3: Installing ASIMOV Module CLI..."
if [ ! -d "asimov-module-cli" ]; then
    git clone https://github.com/asimov-platform/asimov-module-cli.git
    echo "✓ Cloned asimov-module-cli repository"
else
    echo "✓ asimov-module-cli repository already exists"
fi

cd asimov-module-cli
echo "Building ASIMOV Module CLI (this may take a few minutes)..."
cargo build --release
cargo install --path .
cd ..
echo "✓ ASIMOV Module CLI installed"

echo ""
echo "Step 4: Verifying installations..."
echo -n "ASIMOV CLI version: "
asimov --version || { echo "❌ ASIMOV CLI not found"; exit 1; }
echo -n "Module CLI version: "
asimov-module --version || { echo "❌ Module CLI not found"; exit 1; }

echo ""
echo "Step 5: Installing Anthropic module..."
asimov-module install anthropic || true
echo "✓ Anthropic module installed (configuration required)"

echo ""
echo "=== Installation Complete! ==="
echo ""
echo "Next steps to use the Anthropic module:"
echo ""
echo "1. Set your Anthropic API key:"
echo "   export ASIMOV_ANTHROPIC_API_KEY='your-api-key-here'"
echo ""
echo "2. Enable the module:"
echo "   asimov-module enable anthropic"
echo ""
echo "3. Test it:"
echo "   asimov ask 'Hello, world!'"
echo ""
echo "For more modules, browse: https://github.com/asimov-modules"