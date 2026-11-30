# Universal Render Pipeline

Related: [[dependencies/README|Dependencies]]

- **Package ID:** `com.unity.render-pipelines.universal`
- **Version:** 17.0.4
- **Source:** [URP manual](https://docs.unity3d.com/Packages/com.unity.render-pipelines.universal@17.0/manual/index.html)
- **License:** [Unity Companion License](https://unity3d.com/legal/licenses/unity_companion_license)
- **Purpose:** the project's render pipeline for all 3D rendering, lighting, and post-processing.

## Usage constraints

- Pipeline settings live in `Assets/Settings/`: `PC_RPAsset` / `PC_Renderer` and `Mobile_RPAsset` / `Mobile_Renderer`, plus `UniversalRenderPipelineGlobalSettings` and the volume profiles. Change quality per platform through these assets, not per scene.
- Use URP-compatible shaders and materials only. Built-in pipeline shaders render magenta; convert them with **Window > Rendering > Render Pipeline Converter**.
- Write custom shaders with Shader Graph or URP's HLSL includes, not the Built-in pipeline's surface shaders.
- Upgrade the package only together with the Unity editor version it ships with.
