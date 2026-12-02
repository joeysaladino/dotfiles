# dotfiles

Configuration for Linux and macOS. Each tracked configuration belongs under one of these directories.

| Directory | Where it applies |
| --- | --- |
| `common/<tool>/` | Linux and macOS |
| `linux/<tool>/` | Linux only |
| `macos/<tool>/` | macOS only |

The directories will appear as configurations are added. Check [AGENTS.md](AGENTS.md) for maintenance instructions.

## Installation

1. Install the tool using your usual package manager or the tool's installation instructions.
2. Find its configuration in `common/` and the directory for your OS. Read the tool's installation notes in this repo for the exact destination, prerequisites, and how shared settings and platform overrides fit together.
3. Back up any existing configuration. Create the destination's parent directory if needed, then copy the selected file or symlink it using the absolute path to your checkout if the tool supports symlinks. Keep private overrides outside the checkout.
4. Run the tool's configuration check, if available, and reload or restart the tool.

## Before publishing

Review staged files and the history of every branch and tag you intend to publish. Git history can retain removed configs and expose author and committer email addresses. Review those addresses for public release and use a public-safe commit email for future commits. Run a secret scanner against both the files and the history, then review for machine-specific paths and other private details that scanners can miss.
