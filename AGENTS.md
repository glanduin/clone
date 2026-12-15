# AGENTS.md

`clone` is a single-file bash tool that clones a running Raspberry Pi /
Debian-style system onto another disk: it partitions the target, rsyncs root
and boot, rewrites `fstab` and the boot `cmdline.txt`, and installs the
bootloader.

## Safety (most important)

- NEVER run `clone` against a real disk while developing or testing - it
  wipes the destination. Use a loopback image in a VM if you must test, and
  confirm with the user before any destructive command.
- The critical output is bootability: in the clone, `/etc/fstab` and
  `/boot/cmdline.txt` must reference the NEW filesystem UUIDs (or PARTUUIDs,
  matching the original style), otherwise the cloned drive will not boot.
  Both Raspberry Pi and generic Linux layouts must keep working.
- Read `README.md` before changing anything.

## Working on it

- Install dependencies and the tool: `./install.sh --dry-run` first, then
  `./install.sh` (or `--user` for `~/.local/bin`).
- Keep it a single bash file, no build step, minimal dependencies.
- Plain-text logging to `/var/log/clone.log` must stay intact.
- Verify with `bash -n clone` and `make check` - static checks only on a
  running host.
