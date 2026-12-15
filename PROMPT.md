# Agent prompt template

Copy this file, fill in the task, and hand it to an agent.

---

Repository: `glanduin/clone` - single-file bash disk-cloning tool for
Raspberry Pi / Debian-style Linux systems.

Task: <e.g. install clone on this machine / fix cmdline.txt handling for
PARTUUID / support a new bootloader layout>

Environment: <distribution, architecture, source and destination disk layout>

Rules:

- Read `AGENTS.md` and `README.md` first.
- `clone` is destructive: never run it against a real disk in this task. Use
  static checks (`bash -n`, `make check`) and explain your reasoning.
- Keep it a single bash file with minimal dependencies.
- The cloned system's `fstab` and `cmdline.txt` must point at the new
  filesystem identifiers - that is what makes the result bootable.
- Work on a branch and open a PR; don't push to `main` directly.
