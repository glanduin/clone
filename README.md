# clone

Clones a running Raspberry Pi / Debian-style system onto another disk.

It partitions the destination, copies the root and boot filesystems with
`rsync`, rewrites `fstab` and the boot cmdline, and installs the bootloader.
Output is verbose and colorized on the terminal, while `/var/log/clone.log`
stays plain text.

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
