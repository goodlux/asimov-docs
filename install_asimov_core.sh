#!/bin/bash
# ASIMOV Core Components Installation Script
#
# Prerequisites:
# - Rust 1.85+ installed via rustup
# - Run this script from inside your asimov-platform directory
#
# This script will:
# - Clone asimov-cli and asimov-module-cli
# - Build them from source
# - Install them to ~/.cargo/bin

set -e  # Exit on any error

# Verify we're in the right place
if [[ $(basename "$PWD") != "asimov-platform" ]]; then
    echo "⚠️  Warning: Current directory is not named 'asimov-platform'"
    echo "   Current directory: $PWD"
    read -p "   Continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Please run this script from inside your asimov-platform directory"
        exit 1
    fi
fi

echo "=== Installing ASIMOV Core Components ==="
echo "Directory: $PWD"
echo ""

# Install ASIMOV CLI
echo "Step 1: Installing ASIMOV CLI..."
if [ -d "asimov-cli" ]; then
    echo "  Directory asimov-cli already exists, pulling latest..."
    cd asimov-cli
    git pull
else
    echo "  Cloning asimov-cli..."
    git clone https://github.com/asimov-platform/asimov-cli.git
    cd asimov-cli
fi

echo "  Building (this may take a few minutes)..."
cargo build --release --quiet
echo "  Installing to ~/.cargo/bin..."
cargo install --path . --quiet
cd ..
echo "✓ ASIMOV CLI installed"
echo ""

# Install Module CLI
echo "Step 2: Installing ASIMOV Module CLI..."
if [ -d "asimov-module-cli" ]; then
    echo "  Directory asimov-module-cli already exists, pulling latest..."
    cd asimov-module-cli
    git pull
else
    echo "  Cloning asimov-module-cli..."
    git clone https://github.com/asimov-platform/asimov-module-cli.git
    cd asimov-module-cli
fi

echo "  Building (this may take a few minutes)..."
cargo build --release --quiet
echo "  Installing to ~/.cargo/bin..."
cargo install --path . --quiet
cd ..
echo "✓ ASIMOV Module CLI installed"
echo ""

# Verify installations
echo "Step 3: Verifying installations..."
if command -v asimov &> /dev/null; then
    echo "✓ asimov: $(asimov --version)"
else
    echo "❌ asimov not found in PATH"
fi

if command -v asimov-module &> /dev/null; then
    echo "✓ asimov-module: $(asimov-module --version)"
else
    echo "❌ asimov-module not found in PATH"
fi

echo ""
echo "=== Installation Complete! ==="
echo ""
echo "Next steps:"
echo "1. Install a module:     asimov-module install anthropic"
echo "2. Configure API key:    export ASIMOV_ANTHROPIC_API_KEY='your-key'"
echo "3. Enable the module:    asimov-module enable anthropic"
echo "4. Test it out:         asimov ask 'Hello world!'"
echo ""
echo "Find more modules at: https://github.com/asimov-modules"