# Dependencies

Related: [Vault index](../README.md), [[adr/README|Architecture decision records]]

Every package and third-party asset the project depends on. Each entry has its own note with package ID, version, source, license, purpose, and usage constraints. Update this table and the note whenever a dependency is added, removed, or changes version (see [`AGENTS.md`](../../AGENTS.md#dependency-documentation)).

Built-in `com.unity.modules.*` modules and IDE integration packages are not listed.

| Name | Type | Version | License | Note |
|---|---|---|---|---|
| Universal Render Pipeline | UPM (`com.unity.render-pipelines.universal`) | 17.0.4 | Unity Companion License | [[dependencies/Universal Render Pipeline\|URP]] |
| Input System | UPM (`com.unity.inputsystem`) | 1.13.1 | Unity Companion License | [[dependencies/Input System\|Input System]] |
| AI Navigation | UPM (`com.unity.ai.navigation`) | 2.0.6 | Unity Companion License | [[dependencies/AI Navigation\|AI Navigation]] |
| Timeline | UPM (`com.unity.timeline`) | 1.8.7 | Unity Companion License | [[dependencies/Timeline\|Timeline]] |
| Test Framework | UPM (`com.unity.test-framework`) | 1.4.6 | Unity Companion License | [[dependencies/Test Framework\|Test Framework]] |
| {{PROJECT_NAME}}-ThirdParty | Git submodule (`Assets/ThirdParty`) | tracks `main` | Per asset | [[dependencies/ThirdParty Submodule\|{{PROJECT_NAME}}-ThirdParty]] |

## Adding an entry

1. Add the dependency through Unity (Package Manager) or the `ThirdParty` submodule workflow in [`CONTRIBUTING.md`](../../CONTRIBUTING.md#3-third-party-assets-the-thirdparty-rule).
2. Create `docs/dependencies/<Name>.md` with the fields below.
3. Add a row to the table above.
4. If it is a major library, framework, or service, draft a `Proposed` ADR.

```markdown
# <Name>

Related: [[dependencies/README|Dependencies]]

- **Package ID:** `com.vendor.package` (or "none" for Asset Store / ThirdParty content)
- **Version:** 1.2.3 (or commit)
- **Source:** link to the package page, Asset Store listing, or repository
- **License:** license name, with a link
- **Purpose:** what the project uses it for

## Usage constraints

- Rules for using it in this project: settings it depends on, things to avoid, upgrade caveats.
```
