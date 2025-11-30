# ASIMOV Platform: Step-by-Step Setup Guide (macOS)

*Last updated: 2025-11-30*

This guide walks you through setting up the ASIMOV platform on **macOS**, explaining each step clearly so you understand what you're doing and why.

> **Note for Linux/Windows users**: While most commands are the same, shell configuration files differ. See the notes in relevant sections.

## About Shell Configuration on macOS

Starting with macOS Catalina (10.15), Apple changed the default shell from bash to zsh. However, both shells work fine for ASIMOV installation.

**How to check your current shell:**
```bash
echo $SHELL
```
- If it shows `/bin/zsh` or `/usr/bin/zsh` - you're using zsh
- If it shows `/bin/bash` - you're using bash

**Key differences for this guide:**
- **zsh** uses `~/.zshrc` for configuration
- **bash** uses `~/.bash_profile` on macOS (or `~/.bashrc` on Linux)
- All other commands are identical

The guide will show options for both shells where configuration differs.

## Prerequisites

### Step 1: Ensure You Have Rust Installed via rustup

ASIMOV requires Rust 1.85+ with edition 2024 support. The best way to manage Rust is through `rustup`, Rust's official toolchain manager.

### Step 2: Check if You Have Rust Installed Correctly

Run these commands to check your current Rust setup:

```bash
# Check if rustup is installed
which rustup

# Check if Rust is installed
which rustc

# Check your Rust version
rustc --version
```

**What you want to see:**
- `rustup` should return a path like `/Users/yourname/.cargo/bin/rustup`
- `rustc --version` should show version 1.85 or higher

**Red flags to watch for:**
- If `which rustc` returns `/usr/local/bin/rustc` - you have Homebrew Rust (not recommended)
- If `which rustup` returns nothing - you don't have rustup installed
- If version is below 1.85 - you need to update

### Step 3: Install or Fix Your Rust Installation

#### If you don't have Rust at all:

Install Rust via rustup:
```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```

After installation, reload your shell environment:

**For zsh (default on macOS 10.15+):**
```bash
source $HOME/.cargo/env
```

**For bash:**
```bash
source $HOME/.cargo/env
```

> **Note**: Both shells use the same `.cargo/env` file, so this command is identical.

#### If you have Rust via Homebrew (not recommended):

Remove Homebrew's Rust and install rustup instead:
```bash
# Uninstall Homebrew Rust
brew uninstall rust

# Install rustup
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh

# Reload your shell environment (works for both zsh and bash)
source $HOME/.cargo/env
```

#### If you have rustup but old Rust version:

Update to the latest stable version:
```bash
rustup update stable
rustup default stable
```

### Step 4: Verify Your Rust Setup

After installation/update, verify everything is correct:
```bash
# Should show rustup version
rustup --version

# Should show Rust 1.85 or higher
rustc --version

# Should show cargo version
cargo --version
```

## Setting Up ASIMOV

### Step 5: Create Your ASIMOV Platform Directory

Choose where you want to install ASIMOV. This should be wherever you normally keep your code repositories.

```bash
# Navigate to your preferred location
# Examples:
cd ~/Documents        # If you keep code in Documents
cd ~/projects        # If you have a projects folder
cd ~/code           # If you have a code folder
cd ~/repos          # If you have a repos folder

# Create the platform directory
mkdir asimov-platform

# Enter the directory
cd asimov-platform
```

### Step 6: Verify You're in the Right Place

Before proceeding, make sure you're in the correct directory:
```bash
pwd
# Should show: /path/to/your/location/asimov-platform
```

### Step 7: Install the ASIMOV CLI

Now we'll install the main ASIMOV command-line interface. Make sure you're in your `asimov-platform` directory.

1. **Clone the ASIMOV CLI repository:**
   ```bash
   git clone https://github.com/asimov-platform/asimov-cli.git
   ```

2. **Enter the asimov-cli directory:**
   ```bash
   cd asimov-cli
   ```

3. **Build the CLI from source:**
   ```bash
   cargo build --release
   ```
   This will take a few minutes as it downloads and compiles all dependencies. You'll see lots of output about downloading and compiling crates - this is normal.

4. **Install the CLI to your system:**
   ```bash
   cargo install --path .
   ```
   This installs the `asimov` binary to `~/.cargo/bin/`, which should already be in your PATH from the Rust installation.

5. **Return to the platform directory:**
   ```bash
   cd ..
   ```
   You should now be back in `asimov-platform/`

6. **Verify the CLI is installed:**
   ```bash
   asimov --version
   ```
   You should see something like: `ASIMOV 25.0.x`

### Step 8: Install the ASIMOV Module CLI

The Module CLI is a separate tool for managing ASIMOV modules (extensions). Still in your `asimov-platform` directory:

1. **Clone the Module CLI repository:**
   ```bash
   git clone https://github.com/asimov-platform/asimov-module-cli.git
   ```

2. **Enter the asimov-module-cli directory:**
   ```bash
   cd asimov-module-cli
   ```

3. **Build the Module CLI from source:**
   ```bash
   cargo build --release
   ```
   Again, this will take a few minutes to compile.

4. **Install the Module CLI to your system:**
   ```bash
   cargo install --path .
   ```
   This installs the `asimov-module` binary to `~/.cargo/bin/`

5. **Return to the platform directory:**
   ```bash
   cd ..
   ```

6. **Verify the Module CLI is installed:**
   ```bash
   asimov-module --version
   ```
   You should see something like: `asimov-module 25.0.x`

### Step 9: Final Verification

Let's make sure everything is installed correctly:

```bash
# Should show: ASIMOV 25.0.x
asimov --version

# Should show: asimov-module 25.0.x
asimov-module --version
```

If these commands aren't found, ensure `~/.cargo/bin` is in your PATH.

**For zsh (default on macOS 10.15+):**
```bash
echo 'export PATH="$HOME/.cargo/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

**For bash:**
```bash
echo 'export PATH="$HOME/.cargo/bin:$PATH"' >> ~/.bash_profile
source ~/.bash_profile
```

> **Note**: On macOS, bash uses `.bash_profile` for login shells (like Terminal.app), while Linux typically uses `.bashrc`.

## Installing and Configuring Modules

ASIMOV's functionality comes from modules. Each module provides specific capabilities.

### Step 10: Understanding Module Types

Modules provide different capabilities:
- **Prompter modules** (anthropic, openai, ollama) - Enable `asimov ask` command
- **Fetcher modules** (http, chromium) - Enable `asimov fetch` command
- **Reader modules** - Enable `asimov read` command
- **Cataloger modules** - Enable `asimov list` command

### Step 11: Install Your First Module

Let's install the Anthropic module as an example:

```bash
# Install the module
asimov-module install anthropic

# List installed modules
asimov-module list
```

You should see:
```
✗ anthropic  # The ✗ means it's installed but disabled
```

### Step 12: Configure the Module

Most modules need configuration (like API keys):

```bash
# Set your API key as an environment variable (temporary, for this session only)
export ASIMOV_ANTHROPIC_API_KEY="your-anthropic-api-key-here"
```

To make this permanent, add it to your shell configuration:

**For zsh (default on macOS 10.15+):**
```bash
echo 'export ASIMOV_ANTHROPIC_API_KEY="your-anthropic-api-key-here"' >> ~/.zshrc
source ~/.zshrc
```

**For bash:**
```bash
echo 'export ASIMOV_ANTHROPIC_API_KEY="your-anthropic-api-key-here"' >> ~/.bash_profile
source ~/.bash_profile
```

### Step 13: Enable the Module

Once configured, enable the module:

```bash
# Enable the module
asimov-module enable anthropic

# Verify it's enabled
asimov-module list
```

You should now see:
```
✓ anthropic  # The ✓ means it's enabled
```

### Step 14: Test the Module

Test that everything works:

```bash
asimov ask "Hello, can you hear me?"
```

If successful, you'll get a response from Claude!

## Installing Additional Modules

### Browse Available Modules

You can find modules at: https://github.com/asimov-modules

### Common Modules to Install

```bash
# OpenAI GPT support
asimov-module install openai
export ASIMOV_OPENAI_API_KEY="your-key"
asimov-module enable openai

# Local Ollama support
asimov-module install ollama
asimov-module enable ollama  # No API key needed for local

# HTTP fetcher
asimov-module install http
asimov-module enable http

# Browser-based fetcher
asimov-module install chromium
asimov-module enable chromium
```

## Troubleshooting

### Module not found after installation
- Check it's enabled: `asimov-module list`
- Check environment variables are set
- Try disabling and re-enabling: `asimov-module disable <name>` then `asimov-module enable <name>`

### Build failures
- Ensure Rust is 1.85+: `rustc --version`
- Update Rust: `rustup update stable`
- Check for error messages about missing dependencies

### Command not found
- Ensure PATH includes cargo bin: `export PATH="$HOME/.cargo/bin:$PATH"`
- Restart your terminal or reload your shell config:
  - zsh: `source ~/.zshrc`
  - bash: `source ~/.bash_profile`

## Directory Structure After Installation

Your setup should look like this:

```
your-chosen-location/
└── asimov-platform/
    ├── asimov-cli/               # Core CLI
    ├── asimov-module-cli/        # Module manager
    └── install_asimov_core.sh    # Installation script

~/.asimov/
└── modules/
    ├── installed/                # Downloaded modules
    │   ├── anthropic/
    │   └── anthropic.json
    └── enabled/                  # Symlinks to enabled modules

~/.cargo/bin/
├── asimov                        # Main CLI
└── asimov-module                 # Module CLI
```

## Next Steps

1. **Explore available modules**: https://github.com/asimov-modules
2. **Read module documentation**: Each module has its own README
3. **Join the community**: ASIMOV is public domain - contributions welcome!
4. **Build your own modules**: Check the module template repositories

## Quick Reference

```bash
# Core commands
asimov --help                    # Show all commands
asimov ask "question"            # Ask an LLM
asimov fetch <url>               # Fetch data from URL

# Module management
asimov-module list               # List modules
asimov-module install <name>     # Install a module
asimov-module enable <name>      # Enable a module
asimov-module disable <name>     # Disable a module
asimov-module uninstall <name>   # Remove a module
```

## Getting Help

- **GitHub Issues**: Report bugs or request features on the respective repos
- **Documentation**: Check each repository's README
- **Source Code**: Everything is open source and public domain