# ASIMOV Modules: Complete Usage Guide

*Last updated: 2025-11-30*

This guide covers everything you need to know about ASIMOV modules - what they are, how to find them, install them, configure them, and use them effectively.

## What Are ASIMOV Modules?

ASIMOV modules are extensions that provide specific functionality to the ASIMOV platform. The core ASIMOV CLI is just a framework - modules are what make it powerful.

Think of ASIMOV as a Swiss Army knife handle, and modules as the different tools you can attach to it.

## Module Categories

Modules are organized by the capabilities they provide:

### Prompter Modules
Enable the `asimov ask` command for interacting with Large Language Models.

**Examples:**
- `anthropic` - Claude models from Anthropic
- `openai` - GPT models from OpenAI
- `gemini` - Google's Gemini models
- `ollama` - Local models via Ollama
- `xai` - Grok models from xAI

### Fetcher Modules
Enable the `asimov fetch` command for retrieving data from URLs.

**Examples:**
- `http` - Basic HTTP/HTTPS fetching
- `chromium` - Browser-based fetching with JavaScript support
- `brightdata` - Web scraping via Bright Data proxy

### Reader Modules
Enable the `asimov read` command for reading various file formats.

**Examples:**
- `image` - Read image files and metadata
- `vcard` - Read contact card files

### Cataloger Modules
Enable the `asimov list` command for listing and cataloging data.

**Examples:**
- `maildir` - List emails in maildir format
- `mbox` - List emails in mbox format

### Snapshot Modules
Enable the `asimov snap` command for creating snapshots.

**Examples:**
- Various modules support creating snapshots of web pages or data

## Finding Available Modules

### Browse on GitHub
The complete list of modules is at: https://github.com/asimov-modules

Each module has its own repository with:
- README explaining what it does
- Installation requirements
- Configuration options
- Usage examples

### Search from Command Line
Currently, there's no built-in search command, but you can list what's available for installation by browsing the GitHub organization.

## Installing Modules

### Basic Installation

Install a module using the module CLI:
```bash
asimov-module install <module-name>
```

For example:
```bash
asimov-module install anthropic
asimov-module install openai
asimov-module install ollama
```

### What Happens During Installation

When you install a module:
1. The module files are downloaded to `~/.asimov/modules/installed/<module-name>/`
2. A manifest file (`<module-name>.json`) is created with module metadata
3. The module remains **disabled** until you configure and enable it

### Checking Installation Status

List all installed modules and their status:
```bash
asimov-module list
```

You'll see output like:
```
✓ anthropic    # Enabled and ready to use
✗ openai       # Installed but disabled
✗ ollama       # Installed but disabled
```

## Configuring Modules

Most modules require configuration before they can be used. This typically involves setting API keys or endpoints.

### Understanding Module Requirements

When you install a module, it will tell you what configuration it needs:
```bash
asimov-module install anthropic
# Output:
# warn: Module anthropic wasn't enabled automatically due to missing configuration.
# hint: Missing variable: api-key
# hint: Alternative: set environment variable: ASIMOV_ANTHROPIC_API_KEY
```

### Configuration Methods

#### Method 1: Environment Variables (Recommended)

Set the required environment variable:
```bash
# For current session only
export ASIMOV_ANTHROPIC_API_KEY="your-api-key-here"

# To make permanent (zsh)
echo 'export ASIMOV_ANTHROPIC_API_KEY="your-api-key-here"' >> ~/.zshrc
source ~/.zshrc

# To make permanent (bash on macOS)
echo 'export ASIMOV_ANTHROPIC_API_KEY="your-api-key-here"' >> ~/.bash_profile
source ~/.bash_profile
```

#### Method 2: Configuration File
Some modules support configuration files, though environment variables are usually simpler.

### Common Module Configurations

#### Anthropic (Claude)
```bash
export ASIMOV_ANTHROPIC_API_KEY="sk-ant-..."
# Optional: Change model (defaults to Claude Opus)
export ASIMOV_ANTHROPIC_MODEL="claude-3-sonnet-20240229"
```

#### OpenAI (GPT)
```bash
export ASIMOV_OPENAI_API_KEY="sk-..."
# Optional: Change model
export ASIMOV_OPENAI_MODEL="gpt-4"
```

#### Ollama (Local)
```bash
# No API key needed for local models
# Just ensure Ollama is running locally
# Optional: Specify model
export ASIMOV_OLLAMA_MODEL="llama2"
```

#### xAI (Grok)
```bash
export ASIMOV_XAI_API_KEY="your-xai-key"
```

## Enabling and Disabling Modules

### Enable a Module
Once configured, enable the module:
```bash
asimov-module enable anthropic
```

### Disable a Module
To temporarily disable without uninstalling:
```bash
asimov-module disable anthropic
```

### Why Disable Modules?
- Save resources
- Avoid conflicts between similar modules
- Troubleshooting
- Switch between different providers

## Using Modules

Once a module is installed, configured, and enabled, you can use it through the main ASIMOV CLI.

### Using Prompter Modules

Ask questions to LLMs:
```bash
# Uses the first available enabled prompter module
asimov ask "What is the capital of France?"

# Pipe input
echo "Explain this code: print('hello')" | asimov ask

# From a file
cat my_question.txt | asimov ask
```

### Using Fetcher Modules

Fetch content from URLs:
```bash
# Fetch a web page
asimov fetch https://example.com

# Fetch with specific module
asimov fetch -M http https://example.com
```

### Using Multiple Modules of Same Type

If you have multiple prompter modules enabled (e.g., both anthropic and openai), ASIMOV will use the first one it finds. To control which one:

1. Disable the ones you don't want to use right now
2. Or uninstall modules you don't need

## Managing Modules

### Update a Module
Currently, modules don't auto-update. To get the latest version:
```bash
# Uninstall old version
asimov-module uninstall anthropic

# Reinstall
asimov-module install anthropic
```

### Remove a Module
```bash
asimov-module uninstall anthropic
```

This removes the module files from `~/.asimov/modules/installed/`

### View Module Information
```bash
# Get URL for module repository
asimov-module link anthropic

# Open module page in browser
asimov-module browse anthropic
```

## Troubleshooting Modules

### Module Installed but Not Working

1. **Check if it's enabled:**
   ```bash
   asimov-module list
   # Look for ✓ (enabled) vs ✗ (disabled)
   ```

2. **Check configuration:**
   ```bash
   # Verify environment variable is set
   echo $ASIMOV_ANTHROPIC_API_KEY
   ```

3. **Re-enable the module:**
   ```bash
   asimov-module disable anthropic
   asimov-module enable anthropic
   ```

### "Failed to find a module" Error

This means no enabled module provides the capability you're trying to use.

For `asimov ask`:
- Need at least one prompter module installed and enabled
- Check: `asimov-module list` - ensure you see a ✓ next to a prompter module

### API Key Issues

If you get authentication errors:
1. Verify your API key is correct
2. Check you're using the right environment variable name
3. Ensure the variable is exported: `export ASIMOV_ANTHROPIC_API_KEY="..."`
4. Try re-sourcing your shell config

### Module Conflicts

If modules seem to interfere with each other:
1. Disable all modules of that type
2. Enable only the one you want to use
3. Test to isolate the issue

## Advanced Module Usage

### Building Custom Modules

ASIMOV modules are written in Rust and follow a specific interface. See the module template repositories on the ASIMOV GitHub organization for examples.

### Local Module Development

For testing local modules:
1. Build your module locally
2. Symlink it to `~/.asimov/modules/installed/your-module/`
3. Create a manifest file
4. Enable and test

### Module Capabilities

Modules declare their capabilities in their manifest. A single module can provide multiple capabilities (e.g., both fetcher and reader).

## Quick Reference

### Essential Commands

```bash
# Module management
asimov-module list                    # Show all modules and status
asimov-module install <name>          # Install a module
asimov-module enable <name>           # Enable a module
asimov-module disable <name>          # Disable a module
asimov-module uninstall <name>        # Remove a module

# Using modules (through main CLI)
asimov ask "question"                 # Use prompter module
asimov fetch https://url              # Use fetcher module
asimov read file.pdf                  # Use reader module
asimov list directory                 # Use cataloger module
```

### Environment Variables Pattern

All ASIMOV module environment variables follow this pattern:
```
ASIMOV_<MODULE_NAME>_<SETTING>
```

Examples:
- `ASIMOV_ANTHROPIC_API_KEY`
- `ASIMOV_OPENAI_MODEL`
- `ASIMOV_OLLAMA_ENDPOINT`

## Getting Help

- **Module Issues**: Report on the specific module's GitHub repository
- **General ASIMOV Issues**: Report on asimov-cli or asimov-module-cli repos
- **Browse All Modules**: https://github.com/asimov-modules
- **Each module's README**: Best source for module-specific documentation