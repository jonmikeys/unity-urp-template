# Contributing to {{PROJECT_NAME}}

Unity **{{UNITY_VERSION}}** (URP). Version control is **git + Git LFS**, with third-party content in a **submodule**.

## 1. One-time setup

1. Install [Git](https://git-scm.com/) and [Git LFS](https://git-lfs.com/), then run once:

   ```powershell
   git lfs install
   ```

2. Clone **with submodules**:

   ```powershell
   git clone --recurse-submodules https://github.com/{{GITHUB_OWNER}}/{{PROJECT_NAME}}.git
   ```

   Already cloned without them? Run:

   ```powershell
   git submodule update --init
   ```

3. Set up **Unity Smart Merge** (see [section 5](#5-merging-scenes-and-prefabs-unity-smart-merge)).

4. Open the project in Unity Hub with editor **{{UNITY_VERSION}}**.

## 2. Folder layout

Our own content sits **flat** under `Assets/`. Third-party content goes **only** in `Assets/ThirdParty/`.

| Folder | What goes in it |
|---|---|
| `Animations/` | Animation clips, Animator controllers, override controllers |
| `Audio/Music/`, `Audio/SFX/` | Music tracks, sound effects, audio mixers |
| `Materials/` | Materials and physics materials |
| `Models/` | `.fbx` / `.blend` and other 3D source files |
| `Prefabs/` | Prefabs |
| `Scenes/` | Scenes |
| `Scripts/Runtime/` | Gameplay / runtime C# |
| `Scripts/Editor/` | Editor-only C# (excluded from builds) |
| `Settings/` | URP pipeline and renderer assets, volume profiles |
| `Shaders/` | Shaders and Shader Graphs |
| `StreamingAssets/` | Files copied into the build as-is |
| `Textures/` | Textures |
| `UI/` | Sprites, fonts, UI Toolkit files (`.uxml`, `.uss`) |
| `VFX/` | Particle systems, VFX Graph |
| `ThirdParty/` | **Submodule.** Asset Store and vendor content only |

- Don't add a `Resources/` folder unless there's a real need: everything in it ships in the build.
- Want a new top-level folder? Agree on it with the team first.
- The `.gitkeep` files only keep empty folders in git. Delete one once its folder has real content.
- Always move and rename assets **inside the Unity editor**, never in Explorer. Unity has to move each asset's `.meta` file with it, or references break.

## 3. Third-party assets (the ThirdParty rule)

`Assets/ThirdParty/` is its own private repo: [`{{PROJECT_NAME}}-ThirdParty`](https://github.com/{{GITHUB_OWNER}}/{{PROJECT_NAME}}-ThirdParty). Asset Store licenses don't allow redistribution, so **never make it public**.

Asset Store packages import to the vendor's own path (usually `Assets/<Vendor>/`), so each import needs these steps:

1. Import the package in Unity.
2. In the Unity **Project window**, drag the new folder into `Assets/ThirdParty/`.
   - A few packages hardcode their install path. If one breaks after the move, check the vendor's docs, or ask before keeping it outside `ThirdParty/`.
   - The same applies to **TextMesh Pro Essentials** (`Assets/TextMesh Pro`) and **Package Manager samples** (`Assets/Samples`): move them into `ThirdParty/`.
3. Commit and push **inside the submodule**:

   ```powershell
   cd Assets/ThirdParty
   git add -A
   git commit -m "chore: add <package name> <version>"
   git push
   ```

4. Back in the main repo, commit the updated submodule pointer:

   ```powershell
   cd ../..
   git add Assets/ThirdParty
   git commit -m "chore(thirdparty): bump submodule to add <package name>"
   git push
   ```

**Packages from the Package Manager** (Unity registry, git URLs, scoped registries) live in `Packages/manifest.json`, not in `Assets/`. They don't go in the submodule. Commit the `manifest.json` / `packages-lock.json` change in the main repo.

### Pulling teammates' changes

After `git pull`, update the submodule so it matches the pointer the main repo expects:

```powershell
git submodule update --init
```

To make plain `git pull` do this for you, run once:

```powershell
git config submodule.recurse true
```

## 4. Git LFS

Large binaries (models, textures, audio, video, `.unitypackage`, and so on) go through LFS automatically, based on `.gitattributes`. Both repos have their own `.gitattributes`. You don't need to do anything, apart from having Git LFS installed.

Binary files **can't be merged**: if two people change the same `.fbx` or `.psd`, one version wins and the other is lost. Agree in chat before editing a shared binary. (We may add LFS file locking later.)

## 5. Merging scenes and prefabs (Unity Smart Merge)

`.gitattributes` marks Unity YAML files (`.unity`, `.prefab`, `.asset`, `.mat`, `.meta`, `.anim`, `.controller`, and others) to merge with Unity's **UnityYAMLMerge**. Each machine has to define the driver once. Adjust the path to your editor install:

```powershell
git config --global merge.unityyamlmerge.name "Unity SmartMerge (UnityYAMLMerge)"
```

```powershell
git config --global merge.unityyamlmerge.driver "'C:/Program Files/Unity/Hub/Editor/{{UNITY_VERSION}}/Editor/Data/Tools/UnityYAMLMerge.exe' merge -h -p --force %O %B %A %A"
```

```powershell
git config --global merge.unityyamlmerge.recursive binary
```

Without it, git falls back to a plain text merge on those files, which can corrupt scenes and prefabs. After upgrading the Unity editor, update the path.

Even with Smart Merge, two people editing the **same scene** is painful. Prefer:

- Building content as **prefabs** and placing them in scenes.
- Splitting large levels into **additive scenes**.
- Telling the team when you're working in a shared scene.

## 6. Branches, commits, and pull requests

The full rules live in [`AGENTS.md`](AGENTS.md#contribution-workflow). They apply to people and agents alike. In short:

- Never commit to `main` directly. Branch from the latest `main` as `feature/<name>`, `fix/<name>`, `test/<name>` (prototypes not meant to merge), or `chore/<name>` (everything else).
- Commit each verified topic on its own, together with its tests and docs.
- Write commit messages as [Conventional Commits](AGENTS.md#commit-messages): `type(scope): description`, at most 72 characters, imperative and lowercase. Put issue references in the footer (`Refs: #12`, `Closes #12`).
- Open a pull request into `main` with the template, and keep the branch after it merges.
- Agents add no signatures or attribution to commits or pull requests.

## 7. Documentation

Project documentation is the Obsidian vault in [`docs/`](docs/README.md): one folder per feature, dependency notes, and architecture decision records (`docs/adr/`). Document features in the same branch and commits as the code. The writing rules are in [`AGENTS.md`](AGENTS.md#documentation).

## 8. What's not committed

`.gitignore` is GitHub's official [Unity template](https://github.com/github/gitignore/blob/main/Unity.gitignore) with one addition, `.vscode/`. `Library/`, `Temp/`, `Logs/`, `UserSettings/`, builds, and generated `.csproj` / `.sln` files are ignored. Unity regenerates them.
