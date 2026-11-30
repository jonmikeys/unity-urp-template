# AI Navigation

Related: [[dependencies/README|Dependencies]]

- **Package ID:** `com.unity.ai.navigation`
- **Version:** 2.0.6
- **Source:** [AI Navigation manual](https://docs.unity3d.com/Packages/com.unity.ai.navigation@2.0/manual/index.html)
- **License:** [Unity Companion License](https://unity3d.com/legal/licenses/unity_companion_license)
- **Purpose:** NavMesh baking and NavMesh agents for AI pathfinding.

## Usage constraints

- Bake NavMeshes with the `NavMeshSurface` component, not the legacy Navigation window bake.
- Baked NavMesh data is an asset next to the scene; commit it with the scene that uses it.
