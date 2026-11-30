# Test Framework

Related: [[dependencies/README|Dependencies]]

- **Package ID:** `com.unity.test-framework`
- **Version:** 1.4.6
- **Source:** [Test Framework manual](https://docs.unity3d.com/Packages/com.unity.test-framework@1.4/manual/index.html)
- **License:** [Unity Companion License](https://unity3d.com/legal/licenses/unity_companion_license)
- **Purpose:** NUnit-based Edit Mode and Play Mode tests, run from **Window > General > Test Runner**.

## Usage constraints

- Tests live in their own assemblies (`.asmdef` with test references). Edit Mode test assemblies are editor-only; Play Mode test assemblies run in the player loop.
