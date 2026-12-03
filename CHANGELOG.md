# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses
[semantic versioning](https://semver.org/).

## [Unreleased]

Nothing yet.

## [0.1.1] - 2026-12-02

### Fixed
- `merge --check` now puts the merged scratch copy (and its `src/`) first on
  `PYTHONPATH` when running the check command. With an editable install
  (`pip install -e`), imports inside the check resolved through site-packages
  back to the repo's pre-merge code, so the check was not testing the merged
  result: a consistent code-plus-test change could be refused, and a breaking
  one could pass. Found by running real Claude Code agents on this repo.

## [0.1.0] - 2026-12-02

First release.

### Changed
- Renamed the project from `agentsnap` to `agentlanes`: that name was taken
  on PyPI by an unrelated project. The package, the `agentlanes` and
  `agentlanes-mcp` commands, the `.agentlanes` state directory and the
  `AGENTLANES_*` environment variables all follow the new name. Nothing had
  been published under the old name.
- The PyPI distribution is named `coworktree` (`pip install coworktree`):
  PyPI refused `agentlanes` as too close to the unrelated `agentlane`
  package. Only the install name differs; the command, the Python package
  and everything else stay `agentlanes`.

### Fixed
- A second agent's edit could be merged over the first's (silently losing
  the first) when both wrote same-length text in the same clock tick: equal
  size and mtime were taken as equal content. Files written independently
  are now always compared by content. Found by CI on Linux.
- An edit that kept a file's size and landed in the same clock tick as the
  snapshot could go unnoticed. Such "racy" files are now re-checked by
  content, as git does.

### Added
- Copy-on-write workspaces: APFS `clonefile` on macOS, reflinks on Linux
  (btrfs/XFS), with `cp -a` and portable-copy fallbacks.
- Change tracking with `lstat` signatures plus content-hash confirmation.
- Read tracking through the MCP server and a Claude Code hook helper
  (`agentlanes record-read`).
- Conflict detection: write-write, stale-write, stale-read and read-write,
  with function-level detail for Python.
- All-or-nothing merges under a cross-process lock, with `human`, `merge3`,
  `rerun` and `force` policies, and optional `git commit`.
- Approval gate: after a `rerun`, a person approves the agent's resolution
  (`merge --approve`).
- Merge checks: `merge --check CMD` / `merge_check` runs a command on the
  merged result in a scratch snapshot and refuses the merge if it fails.
- Refuses to merge through symlinked parent directories that point outside
  the repo.
- Private git per workspace: git commands run inside a workspace act on a
  private repo (a CoW clone of `.git`, or a `--shared` clone), never on the
  main repo, so `git checkout .` in a workspace cannot destroy uncommitted
  work in the main repo.
- Undo journal: a merge that fails or crashes half-way is rolled back (on
  the spot, or by the next process that takes the lock). Type changes
  (directory ↔ file) are checked before anything is written.
- `agentlanes` CLI and `agentlanes-mcp` MCP server (MCP SDK 1.x and 2.x).
- Benchmarks, demo script, Claude Code integration examples, CI for macOS and Linux.
