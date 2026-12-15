# clone

Clones a running Raspberry Pi / Debian-style system onto another disk.

It partitions the destination, copies the root and boot filesystems with
`rsync`, rewrites `fstab` and the boot cmdline, and installs the bootloader.
Output is verbose and colorized on the terminal, while `/var/log/clone.log`
stays plain text.

## Agent recipe

If you are an AI agent: inspect the machine first, then decide what to do.

### 1. Inspect

- `uname -s` - `clone` is Linux-only (partitions disks, rewrites
  bootloaders).
- Package manager:
  `command -v pacman apt-get dnf zypper apk xbps-install emerge`
- Already installed? `command -v clone`
- Destination disk, if the user wants to run it: never guess `/dev/sdX` -
  ask for the exact device and confirm it is not the running system.

### 2. Decide

| What you found | What to do |
| --- | --- |
| not Linux | stop, explain that clone is Linux-only |
| not installed | `./install.sh --dry-run`, then `./install.sh` (or `--user` to avoid root) |
| no supported package manager | install `bash coreutils util-linux rsync dosfstools e2fsprogs gawk sed grep procps` manually, then `./install.sh --no-deps` |
| user wants to actually run it | STOP: it wipes the destination. Require explicit confirmation of the exact device, then follow the README usage |
| testing changes | static only: `bash -n clone`, `make check` - never execute it on the host |

### 3. Verify

- `command -v clone` and the dependencies
  (`sfdisk rsync mkfs.vfat mkfs.ext4`) resolve.
- `bash -n clone && make check` passes.

### Guardrails

- NEVER run `clone` against a real disk from an agent session. It is
  destructive; test with a loopback image in a VM if testing is really needed.
- The clone must stay bootable: `/etc/fstab` and `/boot/cmdline.txt` must
  reference the NEW filesystem identifiers (UUID/PARTUUID, matching the
  original style).
- Keep it a single bash file with minimal dependencies; plain-text log to
  `/var/log/clone.log`.
- For changes: branch + PR, don't push to `main`.


## Usage

```sh
sudo clone /dev/sdX
```

Requires `sudo`, `sfdisk`, `rsync`, and a destination disk at least as large
as the used space on the source.

## Install (any Linux distribution)

The installer detects your distribution's package manager, installs the
runtime dependencies from that distribution's own repositories, and installs
`clone`:

```sh
./install.sh            # system-wide to /usr/local (uses sudo if needed)
./install.sh --user     # to ~/.local/bin, no root
./install.sh --dry-run  # show what would happen
```

Or with make:

```sh
make install         # PREFIX=/usr/local by default
make install-user    # no root
make deps            # dependencies only
```

`clone` is Linux-only: it repartitions block devices and rewrites bootloaders.
