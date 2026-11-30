# 0002. Keep Third-Party Assets in a Private Submodule

Date: {{SETUP_DATE}}

## Status
Accepted

## Context
The project will use Asset Store and other vendor assets whose licenses forbid redistribution. Those assets must be available to every licensed developer so that a fresh clone opens and builds, without mixing vendor content into the project's own history or exposing it publicly. Asset Store packages import to vendor-chosen paths under `Assets/`.

## Decision
We will keep all local third-party content under `Assets/ThirdParty/<Vendor>/`, which is a Git submodule backed by the private repository `{{PROJECT_NAME}}-ThirdParty` with its own Git LFS configuration. See [0001](0001-use-git-with-git-lfs-for-version-control.md).

## Considered Options
- **Private submodule:** reproducible clones, vendor history separate from project history, access controlled by repository permissions; adds a two-step commit workflow.
- **Keep vendor content out of Git (ignored, installed per developer):** nothing third-party in any repository; every developer must find and install exact versions by hand, and clones do not open cleanly.
- **Commit vendor content into the main repository:** simplest workflow; mixes vendor files into project history and makes the main repository impossible to ever open up.

## Consequences
### Positive
- A clone with `--recurse-submodules` contains everything needed to open and build the project.
- Vendor updates are isolated commits in their own repository, pinned by the main repository.
- Third-party content is clearly separated from the project's flat `Assets/` folders.

### Negative / Trade-offs
- Every third-party change takes two commits: one inside the submodule, one for the pointer in the main repository.
- Developers must clone with `--recurse-submodules` or run `git submodule update --init`.
- Imported packages must be moved into `Assets/ThirdParty/` by hand; packages with hardcoded install paths may need reconfiguring.
- `{{PROJECT_NAME}}-ThirdParty` must stay private, and its LFS usage counts toward the account quota.
