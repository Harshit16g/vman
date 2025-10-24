# vman: Enhanced Virtual Environment Manager

## Introduction

**vman** is a lightweight, Bash-based CLI tool for managing Python virtual environments. It simplifies creating, activating, deactivating, listing, and removing virtual environments (venvs) in a configurable directory. Key features include:

- **Color-coded output** for easy readability (INFO in blue, SUCCESS in green, WARN in yellow, ERROR in red).
- **Tab completion** for commands, environment names, and options.
- **Validation** for environment names (alphanumeric, underscores, hyphens only).
- **Support for custom Python versions** and requirements files.
- **Verbose mode** for debugging.
- **Configurable** default directory and Python version.

vman is designed to be **concise**, **understandable**, and **easy to read**, with highlighted key elements in outputs. It works on Unix-like systems (Linux/macOS) with Bash and Python 3+.

**Version**: 1.0.0  
**License**: MIT (assumed for this tool; customize as needed).  
**Dependencies**: Bash, Python 3, `realpath` (for path resolution).

## Installation

### Prerequisites
- Bash 4.0+.
- Python 3 (for creating venvs).
- `realpath` command (install via `apt install coreutils` on Debian/Ubuntu if missing).

### Step-by-Step Setup
1. **Create the Directory**:
   ```bash
   mkdir -p ~/Repo/Dev/vman
   ```

2. **Download Scripts**:
   - Save [vman.sh](vman.sh) to `~/Repo/Dev/vman/vman.sh`.
   - Save [vman_completion.sh](vman_completion.sh) to `~/Repo/Dev/vman/vman_completion.sh`.
   - Make them executable:
     ```bash
     chmod +x ~/Repo/Dev/vman/vman.sh ~/Repo/Dev/vman/vman_completion.sh
     ```

3. **Add to `~/.bashrc`**:
   Add the following block to your `~/.bashrc` (e.g., at the end, after other aliases):
   ```bash
   # Load the custom virtual environment manager
   # if vman is not required or deleted kindly delete this part of the code to avoid errors
   # dated: oct 24 8:18 AM
   # VMAN CONF STARTS HERE
   if [ -f "$HOME/Repo/Dev/vman/vman.sh" ]; then
     source "$HOME/Repo/Dev/vman/vman.sh"
   fi
   if [ -f "$HOME/Repo/Dev/vman/vman_completion.sh" ]; then
     source "$HOME/Repo/Dev/vman/vman_completion.sh"
   fi
   # VMAN CONF ENDS HERE
   ```

4. **Reload Shell**:
   ```bash
   source ~/.bashrc
   ```

5. **Verify Installation**:
   ```bash
   vman version
   ```
   - Expected: `VMAN : [INFO] vman version 1.0.0`
   - Check completion: `vman <TAB><TAB>` should list commands (e.g., `act create deact`).

### Optional: Prevent Recursive Sourcing
If you encounter `SHLVL` warnings, wrap your entire `~/.bashrc` in a guard:
```bash
if [ -z "$BASHRC_LOADED" ]; then
  export BASHRC_LOADED=1
  # ... all .bashrc content ...
fi
```

## Configuration

vman uses a config file at `~/.vmanrc` for defaults. It auto-creates if missing.

### Config File Format
```
VENV_DIR="/path/to/venvs"  # Default: $HOME/Repo/Dev
DEFAULT_PYTHON="python3.10"  # Default: python3
```

### Commands
- **Show Config**:
  ```bash
  vman config show
  ```
  - Output:
    ```
    VMAN : [INFO] Venv directory: /home/user/Repo/Dev
    VMAN : [INFO] Default Python: python3
    VMAN : [INFO] Config file: /home/user/.vmanrc
    ```

- **Set Venv Directory**:
  ```bash
  vman config set-dir /new/path/to/venvs
  ```
  - Prompts to create the directory if it doesn't exist.
  - Reload shell (`source ~/.bashrc`) to apply changes.
  - Note: Existing venvs are not moved.

Edit `~/.vmanrc` manually and reload for other changes.

## Usage

### Basic Syntax
```bash
vman <command> [args] [--verbose]
```
- `--verbose`: Enable debug output (e.g., full paths).

### Help
```bash
vman help
```
- Displays full usage and commands.

### Commands

| Command | Description | Options/Args |
|---------|-------------|--------------|
| `create <name>` | Create a new venv. | `--python=<version>` (e.g., 3.10) |
| `create_reqs <name>` | Create venv and install from `requirements.txt`. | `--file=<path>` (default: `requirements.txt`) |
| `act <name>` | Activate venv. | None |
| `deact` | Deactivate current venv. | None |
| `list` | List all venvs (active marked with `*`). | None |
| `remove <name>` | Remove venv (prompts for confirmation). | `--force` (skip prompt) |
| `config show` | Show current config. | None |
| `config set-dir <path>` | Set new venv directory. | None |
| `version` | Show vman version. | None |
| `help` | Show this help. | None |

#### Detailed Command Reference

1. **create <name> [--python=<version>]**
   - Creates a venv in `$VENV_DIR/<name>`.
   - Validates `<name>` (alphanumeric, `_`, `-` only).
   - Uses `DEFAULT_PYTHON` or specified version.
   - Example:
     ```bash
     vman create myproject --python=3.10
     ```
     - Output:
       ```
       VMAN : [INFO] Creating environment 'myproject'...
       VMAN : [SUCCESS] Created environment 'myproject' with python3.10.
       VMAN : [INFO] Run: vman act myproject to activate.
       ```

2. **create_reqs <name> [--file=<path>]**
   - Creates venv and installs deps from requirements file.
   - Shows progress dots during `pip install`.
   - Example:
     ```bash
     vman create_reqs django-app --file=reqs.txt
     ```
     - Output (during install):
       ```
       VMAN : [INFO] Installing dependencies from 'reqs.txt'...
       .....
       VMAN : [SUCCESS] Created and populated environment 'django-app'.
       VMAN : [INFO] Run: vman act django-app to activate.
       ```

3. **act <name>**
   - Activates venv (deactivates current if active).
   - Warns if already active.
   - Example:
     ```bash
     vman act myproject
     ```
     - Prompt changes to `(myproject) $ `.

4. **deact**
   - Deactivates current venv.
   - Warns if none active.
   - Example:
     ```bash
     vman deact
     ```

5. **list**
   - Lists venvs in `$VENV_DIR`.
   - Highlights active one.
   - Example Output:
     ```
     VMAN : Virtual environments in /home/user/Repo/Dev
       - myproject
       * django-app (active)
       - testenv
     ```

6. **remove <name> [--force]**
   - Removes venv directory.
   - Deactivates if active; prompts for confirmation unless `--force`.
   - Example:
     ```bash
     vman remove oldproject --force
     ```
     - Output:
       ```
       VMAN : [SUCCESS] Removed environment 'oldproject'.
       ```

7. **config show / set-dir <path>**
   - As described in Configuration.

8. **version**
   - Shows tool version.

## Examples

### Full Workflow
```bash
# Create and populate a project venv
vman create_reqs webapp --file=requirements.txt

# List venvs
vman list

# Activate
vman act webapp

# Work in the venv (e.g., run Python)
python -c "import flask; print('Flask ready!')"

# Deactivate
vman deact

# Remove if needed
vman remove webapp
```

### Verbose Mode
```bash
vman create test --verbose
```
- Adds debug lines like `VMAN : [DEBUG] Path: /home/user/Repo/Dev/test`.

### Tab Completion
- `vman <TAB><TAB>`: Lists commands.
- `vman act <TAB><TAB>`: Lists env names (e.g., `myproject webapp`).
- `vman create new --python=<TAB><TAB>`: Lists versions (3.6–3.12).

## Troubleshooting

| Issue | Solution |
|-------|----------|
| `command not found: vman` | Ensure `source ~/.bashrc` ran; check `type vman`. |
| `SHLVL too high` warning | Add recursion guard to `~/.bashrc` (see Installation). |
| No tab completion | Verify `complete -p vman`; re-source `vman_completion.sh`. |
| `Python interpreter not found` | Install Python version (e.g., `sudo apt install python3.10`). |
| `requirements.txt not found` | Use `--file=<path>` or place file in current dir. |
| Colors not showing | Output piped (e.g., `vman list | grep test`); colors disabled automatically. |
| Invalid env name | Use only letters, numbers, `_`, `-` (e.g., `my-project-1`). |

- **Debug**: Run with `--verbose`; check `~/.vmanrc`.
- **Logs**: Outputs are to stdout; redirect for logs (`vman list > venvs.txt`).
- **Uninstall**: Remove sourcing block from `~/.bashrc` and delete `~/Repo/Dev/vman/`.

## Contributing

- Fork the repo (if hosted).
- Edit scripts and test.
- Submit PRs for features (e.g., conda support, GUI).

## Changelog

- **1.0.0** (Oct 24, 2025): Initial release with core commands, completion, and config.

For issues, file a GitHub issue or extend the scripts. Enjoy streamlined venv management! 🚀
