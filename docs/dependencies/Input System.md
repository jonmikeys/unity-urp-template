# Input System

Related: [[dependencies/README|Dependencies]]

- **Package ID:** `com.unity.inputsystem`
- **Version:** 1.13.1
- **Source:** [Input System manual](https://docs.unity3d.com/Packages/com.unity.inputsystem@1.13/manual/index.html)
- **License:** [Unity Companion License](https://unity3d.com/legal/licenses/unity_companion_license)
- **Purpose:** player input from keyboard, mouse, gamepad, and other devices through action assets.

## Usage constraints

- **Active Input Handling** is currently set to **Both** (Player Settings > Other Settings), so the legacy `UnityEngine.Input` API also works. Prefer the Input System in new code; switching the setting to Input System only would break any legacy `Input` calls.
- Define player input in `.inputactions` assets and reference actions, rather than reading devices directly in gameplay code.
