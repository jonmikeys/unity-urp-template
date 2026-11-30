# Repository Instructions

> This file is the single source of agent instructions. Claude Code reads it as a fallback because the repository has no `CLAUDE.md`. If you ever add a `CLAUDE.md`, it must contain `@AGENTS.md`, or this file stops loading.

## Project Context First

- Before planning or implementing changes, read the documentation vault under `docs/`. Start with [`docs/README.md`](docs/README.md), then read the feature and dependency notes relevant to the task and follow useful wikilinks.
- Before proposing architectural changes, adding dependencies, or altering data schemas or APIs, scan [`docs/adr/`](docs/adr/) for `Accepted` decisions. See [Architecture Decision Records](#architecture-decision-records).
- If an Obsidian vault MCP tool is available, use it to search and read the vault. Verify it points at this project's vault first. If it is unavailable or fails, read the Markdown files directly and continue. Never block work on MCP availability.
- Treat notes as context, not truth. Verify details against the current code, and flag discrepancies rather than assuming the notes are current.

## Unity Changes

- Use Unity Editor `{{UNITY_VERSION}}` unless the task explicitly upgrades the project.
- Keep assets paired with their `.meta` files. Move and rename assets through the Unity editor or `AssetDatabase` so GUIDs are preserved.
- After script or package changes, wait for compilation and check the Unity Console for errors.
- Do not commit generated folders such as `Library/`, `Temp/`, `Logs/`, `Build/`, or `UserSettings/`.

## Coding Conventions

- Avoid redundant guards when the framework already handles the failure path. Rely on its documented behavior rather than duplicating validation or fallback logic.
- Prefer authoring GameObjects, components, and their references in scene files as scaffolding. Do not recreate that setup in code; use runtime creation only when the feature requires dynamic objects.
- Validate required Inspector-assigned references for null during initialization and report missing assignments clearly. Avoid repeating the same checks throughout normal execution.
- Keep `if` conditions simple. Extract complex conditions into clearly named helper methods that express their intent.

Apply [Unity's C# naming guide](https://unity.com/how-to/naming-and-code-style-tips-c-scripting-unity) with these project choices:

- Choose descriptive identifiers; avoid abbreviations, jokes, type-encoding prefixes, and redundant context. Reserve single letters for loops or mathematics.
- Use `PascalCase` for types, methods, properties, and public fields; `camelCase` for parameters and locals.
- Use `m_camelCase` for private instance fields, `s_camelCase` for private static fields, and `k_PascalCase` for constants. Leave public fields and properties unprefixed.
- Name types with nouns, methods with actions, and Booleans with questions (`IsReady`, `HasTarget`, `CanLoad`). Prefix interfaces with `I`.
- Use singular enum names and PascalCase members; pluralize `[Flags]` enum names.
- Keep one MonoBehaviour per file, matching its filename.
- Organize namespaces by folder using dotted PascalCase. Put `using` directives at the top; qualify ambiguous type names.
- Name events by timing (`Loading`, `Loaded`), raisers `OnLoaded`, and handlers `Subject_Loaded`. Prefer `event Action` or `event Action<T>`; introduce payload types when needed.
- Specify access modifiers, declare variables separately, omit default field initializers, and use `var` only when the type is apparent.
- Use kebab-case for USS selectors.

Apply naming changes to new or modified code without unrelated mass renames. Preserve serialized field data with `FormerlySerializedAs` when renaming Inspector fields.

## Third-Party Assets

- Install local third-party assets under `Assets/ThirdParty/<Vendor>/`. That folder is the private `{{PROJECT_NAME}}-ThirdParty` git submodule. Never make it public, and never commit third-party content anywhere else in the main repository.
- When changing third-party content, commit and push inside the submodule first, then commit the updated submodule pointer in the main repository. Keep these commits separate from feature commits.
- Do not add Asset Store plugins to `Packages/manifest.json` unless they are valid UPM packages with a real `package.json`.
- Preserve third-party notices and licenses with installed assets. Never commit license keys.
- Follow the step-by-step import workflow in [`CONTRIBUTING.md`](CONTRIBUTING.md#3-third-party-assets-the-thirdparty-rule).

## Dependency Documentation

- Manage UPM dependencies through Unity and keep `Packages/manifest.json` and `Packages/packages-lock.json` synchronized.
- For each added or changed dependency (UPM package or `ThirdParty` content), update the index at [`docs/dependencies/README.md`](docs/dependencies/README.md) and the dependency's own note. Include package ID (if applicable), version or commit, source link, license, purpose, and usage constraints.
- Adding, removing, or replacing a major library also requires a `Proposed` ADR.

## Documentation

The vault is `docs/`, an Obsidian vault. Its layout:

```text
docs/
├── README.md            vault index
├── <feature-name>/      one folder per substantial feature
├── dependencies/        one note per dependency, plus README.md index
├── adr/                 architecture decision records
└── _templates/          note templates (feature notes and ADR)
```

- Document each substantial feature in its own folder, separate from dependency notes. A feature is substantial when it has its own entry point or system that a teammate would need to learn. Smaller changes update the existing notes.
- Write for a capable developer who is new to the feature: they know Unity and C#, but not this system's context, history, or quirks. Cover the mental model, entry points, setup, examples, lifetimes (scene, persistent, or DI scope), limitations, and common failures. Do not explain general Unity or C# basics.
- Use metasyntactic names such as `Foo`, `Bar`, and `Fizz` in conceptual examples. Use project-specific names only when the example documents real project code or behavior.
- Describe implemented behavior, not plans. Update the notes in the same commit as the change that alters the behavior.
- Use Mermaid when a concept is clearer as a diagram.
- Connect notes with Obsidian wikilinks, such as `[[player-camera/README|Player camera]]`. ADRs are the exception; see below.
- Name folders in kebab-case (`player-camera/`). Number feature notes as `NN Title.md` (`01 Architecture.md`); name dependency notes after the dependency (`Universal Render Pipeline.md`). Each folder's index is `README.md`.

### Feature Folders

Start from the templates in [`docs/_templates/`](docs/_templates/). A feature folder contains:

- `README.md`, in this order:
  1. `# <Feature Name>`
  2. `Related:` line of wikilinks to related features, dependencies, ADRs, and test notes.
  3. One-paragraph definition in plain words, with the issue number.
  4. **Mental model**: an analogy or numbered walkthrough that a newcomer can hold in their head.
  5. A Mermaid diagram, when the flow is clearer to see than to read.
  6. **Entry points**: a table with `What`, `Class`, and `File` columns.
  7. **Notes**: links to the numbered notes, with one line on what each covers.
  8. **Limitations**: known gaps, each with its follow-up issue number.
- Numbered notes, added only when needed. Each starts with a `Related:` line linking back to the README:
  - `01 Architecture.md`: components, lifetimes, data flow, and design rules.
  - `02 Usage.md`: how to use or extend the feature, with setup and examples. Rename it when another word fits better, such as `02 Authoring.md`.
  - `03 Troubleshooting.md`: organized by symptom, with error-code tables (`Code`, `Cause`, `Fix`).
  - `04` and up: topics specific to the feature.
- An `addendum/` subfolder for deeper reference material, with its own `README.md`.

## Architecture Decision Records

### Conventions

- Store all ADRs in [`docs/adr/`](docs/adr/).
- Name them `NNNN-kebab-case-title.md` (for example, `0004-use-redis-for-session-cache.md`). Increment `NNNN` from the highest existing number. This naming is an intentional exception to the vault's note-naming rule.
- Link from ADRs with relative Markdown links (`[0002](0002-foo.md)`), not wikilinks, so the links also work on GitHub.
- Never modify the `Context`, `Decision`, or `Consequences` of an `Accepted` ADR. To change a past decision, create a new ADR and update the old file's `Status` to `Superseded by [NNNN](NNNN-filename.md)`.

### Reading ADRs before coding

- Before proposing architectural changes, adding dependencies, or altering data schemas or APIs, scan `docs/adr/` for `Accepted` decisions.
- Treat `Accepted` ADRs as hard constraints. Do not write code that contradicts them.
- If a request conflicts with an `Accepted` ADR, pause implementation, cite the ADR, explain the conflict, and ask whether to comply with it or draft a superseding ADR.

### When to write an ADR

Draft a new ADR with status `Proposed` whenever a task involves:

- Adding, removing, or replacing a major library, framework, database, or external service.
- Changing system boundaries, authentication flows, API contracts, or data persistence models.
- Making a non-obvious trade-off between performance, security, cost, or maintainability.

Do not create ADRs for routine bug fixes, minor refactors, UI styling tweaks, or standard feature implementations that follow established patterns.

### Writing an ADR

- Use the exact structure in [`docs/_templates/ADR.md`](docs/_templates/ADR.md).
- Keep the whole document under 400 words.
- Focus on why the decision was made, not on step-by-step implementation.
- Reference related ADRs, issues, or PRs with relative links.
- Always set `Status` to `Proposed`, and ask a human to confirm before marking it `Accepted`.

## Contribution Workflow

- Never change `main` directly. Create a branch from the latest `main`, named by the kind of work:
  - `feature/<name>` for a feature (`feature/player-camera`).
  - `fix/<name>` for a bug fix (`fix/camera-jitter`).
  - `test/<name>` for a prototype or experiment that probably won't be merged (`test/vr-locomotion`).
  - `chore/<name>` for anything else: docs-only work, refactors, dependency or `ThirdParty` updates, tooling (`chore/bump-urp`).
- Documentation for a feature or fix belongs on that same branch, never on a separate one.
- Work in topic stages. Verify each one, then commit it on its own, together with its tests and documentation. Never mix unrelated changes into a commit.
- Open a pull request into `main` using [`.github/pull_request_template.md`](.github/pull_request_template.md), and complete its `Summary`, `Changes`, and `Testing` sections. Add the repository owner as a reviewer.
- Do not delete feature branches after their pull requests are merged.
- If you are an agent, do not sign your work: no `Co-Authored-By:` trailers, no "Generated with ..." lines, and no other agent attribution in commit messages or pull request descriptions.

## Commit Messages

### Format

Every commit message must follow this structure:

```text
<type>[optional (<scope>)][optional !]: <description>

[optional body]

[optional footer(s)]
```

### Allowed types

Choose the single most accurate type for the primary intent of the change:

- `feat`: introduces a new feature or capability.
- `fix`: patches a bug or resolves unintended behavior.
- `docs`: changes documentation only (READMEs, vault notes, inline comments, API docs).
- `style`: adjusts formatting, whitespace, or linting without changing logic.
- `refactor`: restructures code without changing external behavior or adding features.
- `perf`: improves runtime speed, memory usage, or overall performance.
- `test`: adds missing tests or updates existing tests.
- `build`: changes build scripts, build settings, or external dependencies (for example `Packages/manifest.json`).
- `ci`: changes continuous integration pipelines, workflows, or deployment configuration.
- `chore`: routine maintenance or tooling that does not affect source or test files (for example a `ThirdParty` submodule bump).
- `revert`: reverts a previous commit; include the reverted commit's SHA in the body.

### Rules for descriptions

1. Use the imperative mood: `add`, `fix`, `remove`, not `added`, `fixes`, `removing`.
2. Start the description with a lowercase letter.
3. Do not end the subject line with a period.
4. Keep the whole subject line (type, scope, and description) to 72 characters or fewer.
5. Add a scope when it helps: a noun in parentheses naming the affected module or component, such as `fix(camera): ...`.
6. Flag breaking changes with `!` before the colon (`feat!: ...` or `feat(api)!: ...`) and explain them in a footer starting with `BREAKING CHANGE:`.

### Issue references

- Put issue references in the footer, never in the subject.
- Use `Refs: #123` for work that advances an issue without finishing it. List several as `Refs: #12, #14`.
- Use `Closes #123` only when the commit is intentionally meant to close the issue.
- Administrative commits unrelated to an issue may omit the reference.

### Decision logic

- If a commit contains unrelated types of change (for example a bug fix and a new feature), split it into separate commits. If splitting is impossible, choose the type with the highest impact: `feat` > `fix` > `perf` > `refactor` > others.
- Do not use informal prefixes such as `wip`, `update`, or `misc` in final commit messages.

### Examples

```text
feat(camera): add third-person orbit camera

Add PlayerCameraController that orbits the player using the
Input System "Look" action, with pitch clamped to -30..70 degrees.

Refs: #12
```

- `fix(camera): prevent jitter on moving platforms`
- `refactor(camera)!: rename CameraRig prefab to PlayerCameraRig`
- `docs: clarify submodule clone steps`
- `build: add Cinemachine 3.1.2`
- `chore(thirdparty): bump submodule to add DOTween`
