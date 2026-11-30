# Unity URP Template

A starting point for Unity 6 URP 3D projects with version control, agent instructions, and documentation already set up:

- Git with Git LFS and Unity Smart Merge (`.gitattributes`, GitHub's official Unity `.gitignore`)
- A flat 3D folder layout under `Assets/`, with third-party content in a private `ThirdParty` submodule
- `AGENTS.md` with workflow, coding, documentation, and ADR rules
- A `docs/` Obsidian vault with templates, dependency notes, and two starting ADRs
- `CONTRIBUTING.md` and a pull request template

## Starting a new project

**Prerequisites:** [Git](https://git-scm.com/), [Git LFS](https://git-lfs.com/), the [GitHub CLI](https://cli.github.com/) signed in (`gh auth login`), and Unity Hub with the editor version in `ProjectSettings/ProjectVersion.txt`.

1. **Create the repository** from this template, either with **Use this template** on GitHub (keep it private), or in one line:

   ```powershell
   gh repo create <owner>/<ProjectName> --template jonmikeys/unity-urp-template --private --clone
   ```

2. **Run setup once** from the new clone's root:

   ```powershell
   .\setup.ps1
   ```

   Optionally pass a company name (default: the GitHub owner): `.\setup.ps1 -Company "Acme Games"`.

   Setup fills in the project name, GitHub owner, Unity version, and date across the docs; sets the product name, company name, and a fresh product GUID in `ProjectSettings`; creates the private `<ProjectName>-ThirdParty` repository and adds it as the `Assets/ThirdParty` submodule; replaces this README with the project's own; deletes itself; then commits and pushes. Before it changes your **global** git config (Unity Smart Merge driver, `git lfs install`), it shows the commands and asks for confirmation.

   If a step fails, fix the cause and run `.\setup.ps1` again: it resumes where it stopped.

3. **Open the folder in Unity Hub** (Add > Add project from disk) with the matching editor version.

Teammates never run setup. They clone the finished project with `git clone --recurse-submodules`.

## Maintaining the template

Changes to this template follow its own `AGENTS.md`: `chore/` branches, Conventional Commits, and pull requests. Projects created earlier keep their copy; template changes never reach them automatically.

- **Upgrading the editor:** open the template in the new Unity version, let it upgrade, check the Console, and commit. The docs pick up the new version at setup time from `ProjectVersion.txt`.
- **No binary assets.** GitHub template repositories cannot contain Git LFS files, so keep the template free of anything `.gitattributes` routes to LFS.
- **Keep the tokens.** Files contain `{{`-style placeholders for the project name, GitHub owner, Unity version, and setup date that `setup.ps1` replaces. Do not fill them in by hand. Obsidian's own `{{title}}` placeholder in `docs/_templates/` is not a setup token and must stay.
- **Porting improvements** found in a real project: generalize them (no project names) and add them here through a pull request.
- **Testing changes to `setup.ps1`:** create a throwaway project from the template, run setup, check the result, then delete the throwaway repositories.
