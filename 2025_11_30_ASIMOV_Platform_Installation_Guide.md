# ASIMOV Platform Installation Guide

*Last updated: 2025-11-30*

This guide documents the complete process for installing and configuring the ASIMOV platform with working modules, based on hands-on experience with the early development version.

## Prerequisites

### Required Software
- **Rust 1.85+** with edition 2024 support
  - Check version: `rustc --version`
  - Install/update via rustup: `curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh`
  - Update existing: `rustup update stable`

### System Requirements
- macOS, Linux, or Windows
- Git for cloning repositories
- Terminal access

## Directory Structure Setup

The ASIMOV platform consists of multiple repositories. For consistency with the official structure, organize them under a single parent directory called `asimov-platform`.

First, navigate to wherever you keep your code repositories (e.g., `~/Documents`, `~/projects`, `~/code`, `~/repos`, etc.), then create the platform directory:

```bash
# Navigate to your preferred location for code projects
cd ~/your-preferred-location

# Create and enter the platform directory
mkdir asimov-platform
cd asimov-platform
```

All ASIMOV components will be cloned into this directory.

## Core Components Installation

### 1. Install ASIMOV CLI

The CLI is the main command-line interface for ASIMOV.

```bash
# Clone the repository
git clone https://github.com/asimov-platform/asimov-cli.git
cd asimov-cli

# Build from source (requires Rust 1.85+)
cargo build --release

# Install to ~/.cargo/bin
cargo install --path .

# Verify installation
asimov --version  # Should show: ASIMOV 25.0.x
```

**Alternative: Install from crates.io**
```bash
cargo install asimov-cli
```

### 2. Install ASIMOV Module CLI

The module CLI manages ASIMOV modules (extensions).

```bash
# Clone the repository
cd ~/repos/asimov-platform
git clone https://github.com/asimov-platform/asimov-module-cli.git
cd asimov-module-cli

# Build from source
cargo build --release

# Install to ~/.cargo/bin
cargo install --path .

# Verify installation
asimov-module --version  # Should show: asimov-module 25.0.x
```

**Note**: Installing from crates.io (`cargo install asimov-module-cli`) may fail due to version mismatches. Building from source is recommended.

## Module Installation

### Understanding the Module System

ASIMOV uses a modular architecture where functionality is provided by modules:

- **Module Directory**: `~/.asimov/modules/`
  - `installed/` - Contains installed modules and their manifests
  - `enabled/` - Symlinks to enabled modules

- **Module Manifest**: Each module has a `.json` file describing its capabilities, configuration requirements, and provided programs.

### Installing the Anthropic Module (Example)

```bash
# Install the module
asimov-module install anthropic

# The module will install but may show a warning about missing configuration
```

### Configuring Modules

Modules often require API keys or other configuration:

```bash
# Set API key via environment variable
export ASIMOV_ANTHROPIC_API_KEY="your-api-key-here"

# Enable the module
asimov-module enable anthropic

# Verify module is enabled
asimov-module list
# Should show: ✓ anthropic (enabled) or ✗ anthropic (disabled)
```

## Using ASIMOV

### Basic Commands

```bash
# Ask an LLM a question (requires prompter module like anthropic)
asimov ask "Hello, how are you?"

# Fetch data from a URL (requires fetcher modules)
asimov fetch https://example.com/

# List available commands
asimov --help
```

### Module Capabilities

Different modules provide different capabilities:
- **prompter**: Enables `asimov ask` command (e.g., anthropic, openai, ollama)
- **fetcher**: Enables `asimov fetch` command (e.g., http, chromium)
- **reader**: Enables `asimov read` command
- **cataloger**: Enables `asimov list` command

## Troubleshooting

### Common Issues and Solutions

#### 1. "error: feature `edition2024` is required"
**Solution**: Update Rust to version 1.85 or later:
```bash
rustup update stable
rustc --version  # Verify version is 1.85+
```

#### 2. "asimov: command not found: asimov-module"
**Solution**: The asimov-module-cli needs to be installed separately. It's not a subcommand of asimov.

#### 3. "error: failed to find a module for prompting"
**Solution**: Install and enable a prompter module:
```bash
asimov-module install anthropic
export ASIMOV_ANTHROPIC_API_KEY="your-key"
asimov-module enable anthropic
```

#### 4. Module installed but not working
**Check**:
- Module is enabled: `asimov-module list`
- Required environment variables are set
- Module binary exists: `ls ~/.asimov/modules/installed/<module>/bin/`

### Directory Structure Reference

After successful installation, your directory structure should look like:

```
your-chosen-location/
└── asimov-platform/
    ├── asimov-cli/           # Main CLI
    ├── asimov-module-cli/    # Module manager
    └── asimov-modules/       # Individual modules (optional)
        └── asimov-anthropic-module/

~/.asimov/
├── modules/
│   ├── installed/        # Installed modules
│   │   ├── anthropic/    # Module files/binaries
│   │   └── anthropic.json # Module manifest
│   └── enabled/          # Symlinks to enabled modules
└── config.toml          # Configuration (if exists)

~/.cargo/bin/
├── asimov               # Main CLI executable
└── asimov-module        # Module CLI executable
```

## Building Modules from Source (Optional)

If you want to build modules from source instead of using pre-built versions:

```bash
# Clone specific module
cd ~/repos/asimov-platform
mkdir asimov-modules
cd asimov-modules
git clone https://github.com/asimov-modules/asimov-anthropic-module.git

# Build the module
cd asimov-anthropic-module
cargo build --release

# The binary will be in target/release/
# e.g., target/release/asimov-anthropic-prompter
```

## Complete Installation Script

Here's a script that automates the entire installation:

```bash
#!/bin/bash
# ASIMOV Platform Installation Script

# Create directory structure
mkdir -p ~/repos/asimov-platform
cd ~/repos/asimov-platform

# Install ASIMOV CLI
echo "Installing ASIMOV CLI..."
git clone https://github.com/asimov-platform/asimov-cli.git
cd asimov-cli
cargo build --release
cargo install --path .
cd ..

# Install ASIMOV Module CLI
echo "Installing ASIMOV Module CLI..."
git clone https://github.com/asimov-platform/asimov-module-cli.git
cd asimov-module-cli
cargo build --release
cargo install --path .
cd ..

# Verify installations
echo "Verifying installations..."
asimov --version
asimov-module --version

# Install and configure anthropic module
echo "Installing Anthropic module..."
asimov-module install anthropic

echo "Setup complete! To use the anthropic module:"
echo "1. Set your API key: export ASIMOV_ANTHROPIC_API_KEY='your-key'"
echo "2. Enable the module: asimov-module enable anthropic"
echo "3. Test it: asimov ask 'Hello world'"
```

## Notes on Development Status

As of November 2025, ASIMOV is under heavy development:
- The module discovery system is still being refined
- Documentation is sparse
- Some features mentioned in docs/code may not be fully implemented
- Version numbers are using development releases (25.0.0-dev.x)

Despite this, the core functionality works well once properly configured.

## Additional Resources

- **ASIMOV CLI**: https://github.com/asimov-platform/asimov-cli
- **Module CLI**: https://github.com/asimov-platform/asimov-module-cli
- **Available Modules**: https://github.com/asimov-modules
- **Community**: The Unlicense (public domain)

## Contributing

ASIMOV is public domain software. To contribute:
1. Fork the relevant repository
2. Make your changes
3. Submit a pull request

The maintainers are responsive to issues and PRs despite the early development stage.