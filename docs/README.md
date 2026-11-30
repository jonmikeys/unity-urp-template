# {{PROJECT_NAME}} Documentation Vault

This folder is an [Obsidian](https://obsidian.md/) vault. Open `docs/` as a vault in Obsidian, or read the Markdown files directly. The rules for writing notes live in [`AGENTS.md`](../AGENTS.md#documentation); this page is the map.

## Layout

```text
docs/
├── README.md            this index
├── <feature-name>/      one folder per substantial feature
├── dependencies/        one note per dependency, plus an index
├── adr/                 architecture decision records
└── _templates/          note templates
```

- **Folders** use kebab-case: `player-camera/`.
- **Feature notes** use `NN Title.md`: `01 Architecture.md`. **Dependency notes** are named after the dependency: `Universal Render Pipeline.md`. Each folder's index is `README.md`.
- **ADRs** are the exception: `NNNN-kebab-case-title.md`.
- **Links** are Obsidian wikilinks (`[[player-camera/README|Player camera]]`), except inside ADRs, which use relative Markdown links.

## Features

No features are documented yet. Add a link here for each new feature folder.

<!-- - [[player-camera/README|Player camera]]: one-line summary -->

## Reference

- [[dependencies/README|Dependencies]]: every package and third-party asset, with version, license, and purpose.
- [[adr/README|Architecture decision records]]: why the project is built the way it is.

## Starting a feature folder

1. Create `docs/<feature-name>/`.
2. Insert the templates with Obsidian's **Templates: Insert template** command, or copy them from `_templates/`:
   - [[_templates/Feature README|Feature README]] → `README.md`
   - [[_templates/Architecture|Architecture]] → `01 Architecture.md`
   - [[_templates/Usage|Usage]] → `02 Usage.md`
   - [[_templates/Troubleshooting|Troubleshooting]] → `03 Troubleshooting.md`
3. Delete the sections and notes that don't apply, and add `04` and up for topics specific to the feature.
4. Link the folder from the **Features** list above.

## Obsidian setup

Only the core configuration is committed (`.obsidian/app.json`, `appearance.json`, `core-plugins.json`, `templates.json`). Your workspace layout and community plugins stay local. Install any community plugins you like, such as a vault MCP server for agents.
