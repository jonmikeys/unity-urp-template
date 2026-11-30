# 0001. Use Git with Git LFS for Version Control

Date: {{SETUP_DATE}}

## Status
Accepted

## Context
{{PROJECT_NAME}} is a Unity 6 URP 3D project that will accumulate large binary assets (models, textures, audio) alongside text-serialized Unity YAML and C# code. The team already works with GitHub and Git tooling. Plain Git stores every version of every binary in history, which bloats clones quickly, and Unity scenes and prefabs merge poorly as plain text.

## Decision
We will use Git hosted on private GitHub repositories, with Git LFS for binary asset types and Unity Smart Merge (UnityYAMLMerge) for Unity YAML files, configured through the community `Unity.gitattributes` and GitHub's official `Unity.gitignore`.

## Considered Options
- **Git + Git LFS:** familiar tooling, GitHub PR workflow, binaries kept out of history; LFS storage and bandwidth are metered and binaries cannot be merged.
- **Unity Version Control (Plastic SCM):** built into the editor with file locking; a second toolchain for the team and less familiar. Its package (`com.unity.collab-proxy`) was removed.
- **Plain Git without LFS:** no quotas, but repository size grows with every binary revision, and moving files into LFS later requires rewriting history.

## Consequences
### Positive
- Standard Git workflow with branches, pull requests, and review on GitHub.
- Clones stay small; binaries download as LFS objects.
- Scenes and prefabs merge structurally when each machine configures the Smart Merge driver.

### Negative / Trade-offs
- GitHub's LFS storage and bandwidth quota applies to the account, and third-party assets consume it too.
- Binary files cannot be merged; concurrent edits to one binary lose one person's work. LFS file locking is deferred until needed.
- Every developer must install Git LFS and configure the Smart Merge driver (see [`CONTRIBUTING.md`](../../CONTRIBUTING.md)).
