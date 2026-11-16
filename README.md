# comfyui-scripts

## Installation

Run `install-comfy.cmd` from a terminal (Command Prompt or PowerShell):

```cmd
scripts\install-comfy.cmd
```

The script must be run with Conda available on `PATH`. It will:

1. Create a Conda environment (`comfy-<name>`) with Python 3.12.
2. Install `comfy-cli` and supporting pip packages.
3. Detect the GPU (NVIDIA, AMD, or fall back to CPU) and install ComfyUI with the appropriate flags.
4. Install the custom nodes listed in `customnodes.txt` (one per line, `#` comments allowed).
5. Create the workspace under `..\installs\<name>` with shared `..\common` directories (`models`, `output`, `input`, `workflows`) linked via junctions.
6. Generate a `run.cmd` launch script inside the workspace.

### Options

```cmd
install-comfy.cmd [--name <dir>] [--customnodes <path>] [--skip-custom-nodes]
```

- `--name <dir>` — Name for the install directory and Conda env. Default: a date-timestamp such as `comfy-2026.11.06-1310`.
- `--customnodes <path>` — Path to a `.txt` file listing custom nodes, one per line. Default: `customnodes.txt` next to the script.
- `--skip-custom-nodes` — Skip custom node installation entirely.
- `--help` — Show usage help and exit.

### Examples

```cmd
:: Default install (timestamped name, nodes from customnodes.txt)
install-comfy.cmd

:: Named install with a custom node list
install-comfy.cmd --name my-comfy --customnodes my-nodes.txt

:: Base install without any custom nodes
install-comfy.cmd --name base --skip-custom-nodes
```

### Launching

After a successful install, launch ComfyUI with the generated script:

```cmd
..\installs\<name>\run.cmd
```

## install-comfy.sh

macOS/Linux equivalent of `install-comfy.cmd`.

## Uninstallation

Run `uninstall-comfy.cmd` from a terminal:

```cmd
scripts\uninstall-comfy.cmd
```

### Removing specific installs

Pass one or more install names to remove them individually:

```cmd
uninstall-comfy.cmd comfy-2026.11.06-1310
uninstall-comfy.cmd old-install another-install
```

Each removal deletes the corresponding `comfy-<name>` Conda environment and its workspace under `..\installs\<name>`.

### Interactive mode

Run with no arguments to enter interactive mode. The script lists all installs sorted by creation time, keeps the most recent one, and prompts before removing all the others:

```cmd
uninstall-comfy.cmd
```

Press Enter to proceed with the removal, or Ctrl-C to cancel.

## uninstall-comfy.sh

macOS/Linux equivalent of `uninstall-comfy.cmd`.
