# SubUI v2

SubUI v2 is a modular Roblox/Luau UI library with configuration persistence, theme binding, accessibility utilities, and an executor-agnostic standalone bundle.

## Quick start

Use the source tree as a ModuleScript hierarchy or require the generated dist/SubUI.lua bundle. The minimal flow is to require SubUI, call CreateWindow, create a tab and add a flagged control.

See docs/GETTING_STARTED.md, docs/API.md, and docs/COMPONENTS.md.

## Development

Run pwsh -File scripts/build.ps1, then pwsh -File tests/regressions.ps1. The compiler check and runtime behavior matrix are recorded in docs/QA_REPORT.md.
