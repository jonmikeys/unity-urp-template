# {{PROJECT_NAME}}-ThirdParty

Related: [[dependencies/README|Dependencies]], [ADR 0002](../adr/0002-keep-third-party-assets-in-a-private-submodule.md)

- **Package ID:** none (git submodule)
- **Version:** tracks `main`; the main repository pins a specific commit
- **Source:** [github.com/{{GITHUB_OWNER}}/{{PROJECT_NAME}}-ThirdParty](https://github.com/{{GITHUB_OWNER}}/{{PROJECT_NAME}}-ThirdParty) (private)
- **License:** per asset. Each vendor folder keeps its own license and notices. Asset Store content is under the Asset Store EULA and must not be redistributed.
- **Purpose:** holds Asset Store and other vendor content at `Assets/ThirdParty/<Vendor>/`.

## Contents

No vendor content yet. Add a note per asset or package placed here (for example `docs/dependencies/DOTween.md`), and a row in the [[dependencies/README|index]].

## Usage constraints

- The repository must stay private.
- Commit and push inside the submodule first, then commit the pointer in the main repository. See [`CONTRIBUTING.md`](../../CONTRIBUTING.md#3-third-party-assets-the-thirdparty-rule).
- Clone with `--recurse-submodules`, or run `git submodule update --init` after cloning.
