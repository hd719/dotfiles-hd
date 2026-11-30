# dotfiles-hd

Terminal and editor setup for Hamel's Resilience Work Mac. Follow the
[Work Mac runbook](hosts/mac-work/README.md) to install, repair, or verify it.

Clone at the path used by the Work Mac's shell and configuration links:

```bash
mkdir -p "$HOME/Developer"
git clone git@github.com:hd719/dotfiles-hd.git "$HOME/Developer/dotfiles-hd"
```

- `hosts/mac-work/` owns the Brewfile, linker, shell reference, and work launchers.
- `config/` holds the app configs and shared shell files the Work Mac uses.
- `bash hosts/tests/run.sh` checks the linker, shell, and Herdr workflows.

The personal Mac profiles are available in Git history. The Air, Studio, and Mini
are managed in `dotfiles-hd-v2`.
