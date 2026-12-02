# Maintaining the dotfiles

This repository is intended for public release and holds portable configuration for Linux and macOS.

## Add or change a configuration

- Put files that work on both systems in `common/<tool>/`. Put OS-specific files in `linux/<tool>/` or `macos/<tool>/`. Preserve filenames required by the tool.
- Keep shared settings in one place. Where the tool supports imports or overrides, use those for platform differences and document the load order. Otherwise, put complete platform-specific variants under the appropriate OS directories.
- Use tool-supported home directory or environment expansion and feature detection where practical. Avoid assumptions about usernames, home directory layouts, installed binaries, or package manager paths.
- Add or update installation notes with the supported OS, dependencies, exact destination for each applicable OS, and any validation or reload command. Use `$HOME` or the tool's documented environment variables in examples where supported.
- Validate syntax with the tool on each supported OS when available. Report which platforms were actually tested. Use a temporary home or config directory when possible.

## Install or update a machine

- Inspect existing config files and symlinks at the documented destinations. Preserve local edits and back up files before replacing them. Avoid force-linking over existing files.
- Apply shared config and only the matching OS configuration, following the tool's documented load order. Use copies or symlinks as supported by the tool. Keep private overlays outside the checkout.
- Change live configuration only when the user asks to install or update it. When uninstalling, remove only the installed links or known copies and restore backups as applicable.

## Keep the repository safe to publish

- Never put credentials, tokens, keys, private contact details, private hosts or network addresses, or user- and machine-specific paths in tracked files, examples, or commit messages. Use placeholders and supply real values through local config, environment variables, or a credential store.
- Import settings selectively. Review generated files and symlink targets before staging. Avoid copying whole live configuration directories, which can contain authentication state, caches, and history.
- Review `git status --short` and `git diff --cached` before committing. Scan staged content for secrets. Before publishing, also scan reachable history and review branch and tag names, commit messages, and commit identities. Treat ignore rules as a convenience.
- If a sensitive value has been committed, avoid repeating it in output. Identify the affected refs and paths, recommend revoking or rotating exposed credentials, and obtain approval before rewriting shared history.
