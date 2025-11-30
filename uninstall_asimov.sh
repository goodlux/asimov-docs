#!/bin/bash
# ASIMOV Platform Complete Uninstall Script
# This removes all ASIMOV components for a clean reinstall

echo "=== ASIMOV Platform Uninstall Script ==="
echo "This will remove:"
echo "  - ASIMOV CLI and Module CLI from ~/.cargo/bin"
echo "  - ASIMOV configuration from ~/.asimov"
echo "  - Homebrew-installed ASIMOV modules"
echo ""
echo "Optional: This can also check/remove Rust installations"
echo "(You may want to keep Rust for other projects)"
echo ""
read -p "Continue with uninstall? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]
then
    echo "Uninstall cancelled."
    exit 1
fi

echo ""
echo "Step 1: Removing ASIMOV binaries from cargo..."
rm -f ~/.cargo/bin/asimov
rm -f ~/.cargo/bin/asimov-module
echo "✓ Removed cargo binaries"

echo ""
echo "Step 2: Removing ASIMOV configuration directory..."
if [ -d ~/.asimov ]; then
    rm -rf ~/.asimov
    echo "✓ Removed ~/.asimov directory"
else
    echo "✓ ~/.asimov directory not found (already clean)"
fi

echo ""
echo "Step 3: Removing Homebrew-installed modules..."
# Check if any asimov modules are installed via Homebrew
if command -v brew &> /dev/null; then
    INSTALLED_MODULES=$(brew list 2>/dev/null | grep asimov- || true)
    if [ -n "$INSTALLED_MODULES" ]; then
        echo "Found Homebrew packages:"
        echo "$INSTALLED_MODULES"
        echo "$INSTALLED_MODULES" | xargs brew uninstall 2>/dev/null || true
        echo "✓ Removed Homebrew packages"
    else
        echo "✓ No Homebrew ASIMOV packages found"
    fi
else
    echo "✓ Homebrew not found (skipping)"
fi

echo ""
echo "Step 4: Cleaning up repository directories..."
echo "Note: Repository directories in ~/repos/asimov* are preserved."
echo "Delete manually if needed:"
echo "  rm -rf ~/repos/asimov"
echo "  rm -rf ~/repos/asimov-platform"

echo ""
echo "Step 5: Checking Rust installation..."
echo "Current Rust installations:"
echo ""

# Check for rustup
if command -v rustup &> /dev/null; then
    echo "✓ rustup found at: $(which rustup)"
    rustup show
else
    echo "✗ rustup not found"
fi

# Check for Homebrew Rust
if command -v brew &> /dev/null && brew list rust &>/dev/null; then
    echo ""
    echo "⚠️  Rust installed via Homebrew (not recommended for ASIMOV)"
    echo "   This can cause version conflicts."
    read -p "   Remove Homebrew Rust? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        brew uninstall rust
        echo "✓ Removed Homebrew Rust"
    fi
fi

# Check for standalone Rust
if [ -f /usr/local/bin/rustc ] && ! command -v rustup &> /dev/null; then
    echo ""
    echo "⚠️  Standalone Rust installation found (not managed by rustup)"
    echo "   ASIMOV requires rustup for proper version management."
    echo "   Consider removing and reinstalling via rustup."
fi

echo ""
echo "=== Uninstall Complete ==="
echo ""
echo "ASIMOV has been removed from your system."
echo ""
echo "For a clean Rust setup (if needed):"
echo "1. Remove any Homebrew Rust: brew uninstall rust"
echo "2. Install rustup: curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh"
echo "3. Restart your terminal or run: source ~/.cargo/env"
echo ""
echo "Then run the ASIMOV installer."