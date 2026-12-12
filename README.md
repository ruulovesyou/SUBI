# SubUI v2

SubUI v2 is a modular Roblox/Luau UI library with configuration persistence, theme binding, accessibility utilities, and an executor-agnostic standalone bundle.

## Quick start

SubUI is an executor-based library. Use the generated root main.lua entrypoint with loadstring, or use the loader at the top of example.lua, which fetches the stable dev/main.lua GitHub path and supports an explicit local override. The source tree stays modular for development and is not a Roblox Studio ModuleScript package.

See docs/GETTING_STARTED.md, docs/API.md, and docs/COMPONENTS.md.

## Development

Run pwsh -File scripts/build.ps1, then pwsh -File tests/regressions.ps1. The compiler check and runtime behavior matrix are recorded in docs/QA_REPORT.md.
