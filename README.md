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

## Install

```sh
sudo install -m 755 -o root -g root clone /usr/local/bin/clone
```
