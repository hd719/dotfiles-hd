# dotfiles-hd

Run `git status --short --branch` before editing. Read the
[Work Mac runbook](hosts/mac-work/README.md) for the approved install path,
managed links, pinned tools, and live verification. Compare tracked sources
with live destinations before changing a Work Mac.

- Use the Work Mac Brewfile and seven-link installer. Keep the live
  `~/.zshrc`, Git identity, project runtimes, credentials, certificates,
  Docker state, and company-managed apps machine-owned.
- Preserve `~/Developer/dotfiles-hd`, the paths used by existing app and shell
  links, and the linker's backups. Verify applied links with `readlink` and
  confirm each target exists.
- Keep Git aliases in `config/git/aliases.gitconfig` and add only the include
  documented in the runbook.
- Report company policy and device management blockers. Use the approved
  installation path. Get explicit approval before changing the state of a
  production service.
- Run `bash hosts/tests/run.sh` and `git diff --check`. Use `bash -n` or
  `zsh -n` for affected shell files and `mdformat --check` for edited Markdown.
  Check the fresh-shell commands in the runbook when verifying the Work Mac.
- Commit or push only when Hamel asks. Verify the GitHub actor before each
  write. Use `arbiter-hd` from the development Mac through `github.com-arbiter`
  directly to `hd719/dotfiles-hd`.
