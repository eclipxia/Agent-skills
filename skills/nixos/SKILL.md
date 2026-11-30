---
name: nixos
description: >-
  Work on the user's NixOS system, which is managed with flakes. Use whenever
  the user mentions NixOS, nix, flake.nix, flake.lock, nixos-rebuild,
  home-manager, nix-darwin, nix develop, nix shell, nix build, overlays,
  modules, options, packages missing from the system, or asks to install,
  enable, configure or change anything on their machine that NixOS owns, even
  if they never say "flake". On first use it asks where the flake is, learns
  how the config is laid out, and records that in user-config.md so later runs
  start informed.
---

> **Git:** whenever this skill changes files in a git repo (branches, commits, PRs, merges), also follow the `git-workflow` skill.

# NixOS (flakes)

The user runs NixOS with **flakes**. Never suggest channels, `nix-env -i`,
`nix-channel`, or editing `/etc/nixos/configuration.nix` directly: those bypass
the flake and drift from it. Use flake-style commands (`nix build .#x`,
`nix shell nixpkgs#x`, `nixos-rebuild switch --flake <path>#<host>`).

## Step 0: load or create the user config

Look for `user-config.md` next to this `SKILL.md` (resolve the real path of
this file first; it may be symlinked).

- **Exists:** read it, trust it, and skip to "Working". Verify the flake path
  still exists before editing; if it moved, ask and update the file.
- **Missing (first run):** do the onboarding below before anything else.

## First-run onboarding

1. **Ask where the flake is.** Offer likely guesses (`~/nixos-config`,
   `~/.config/nixos`, `/etc/nixos`) and let them answer in their own words.
2. **Read it.** Start at `flake.nix`, then follow imports. Learn, don't guess:
   - inputs (nixpkgs channel/branch, home-manager, others) and how they follow
   - hosts (`nixosConfigurations.*`) and which host this machine is
     (`hostname`)
   - layout: where modules, packages, overlays, users and secrets live
   - home-manager: standalone or as a NixOS module, and where its files live
   - conventions: custom option namespace (e.g. `myConfig.*`), how modules are
     enabled, formatter (`nixfmt`, `alejandra`), where a new package normally goes
   - the rebuild workflow: command used, whether git must track new files
     (flakes ignore untracked files), any wrapper (`nh`, `just`, a script)
   - secrets tool (sops-nix, agenix) and whether the flake is a git repo
3. **Confirm briefly.** Summarize what you learned in a few lines and ask only
   about what you could not determine.
4. **Write `user-config.md`** next to this file using the template below.
   This is the "modify the skill" step: it is what makes the next run
   informed. Keep it short and factual, no secrets.

```markdown
# NixOS user config (learned)
- Flake path: <absolute path>
- This host: <name>   Other hosts: <names>
- Inputs: <nixpkgs branch, home-manager, ...>
- Layout: <where modules / packages / overlays / users live>
- Home-manager: <standalone | NixOS module>, files at <path>
- Conventions: <option namespace, how a module is enabled, formatter>
- Rebuild: `<exact command>`   Test first: `<command>`
- Gotchas: <git add new files, secrets tool, anything surprising>
```

## Working

- Follow the conventions in `user-config.md`; put new things where the user's
  layout already puts similar things instead of inventing structure.
- Prefer a module option (`programs.x.enable`, `services.x`) over a bare
  package in `environment.systemPackages` when one exists. Check with
  `nixos-option` or search.nixos.org rather than guessing option names.
- For a one-off tool, use `nix shell nixpkgs#x` or `nix run`, not a rebuild.
- `git add` new files before building if the flake is a git repo.
- Validate before applying: `nix flake check` or `nixos-rebuild build --flake`
  / `dry-build`. Do **not** run `switch` or `nix flake update` unless asked:
  switching changes the live system, and updating moves every input.
- Edit the flake, then show or run the rebuild command from the config; don't
  edit generated or store paths.

## Keeping the config current

When you learn something durable that is not in `user-config.md` (the user
corrects you, moves the flake, adds a host, changes a convention), update that
file in the same turn. Do not record one-off task details.
