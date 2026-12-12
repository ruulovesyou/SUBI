# QA report

## Verified

- Regression contracts pass with pwsh -File tests/regressions.ps1.
- scripts/build.ps1 produces dist/SubUI.lua from all 70 source modules.
- scripts/build.ps1 also produces root main.lua, content-equivalent to dist/SubUI.lua after line-ending normalization.
- Source and generated bundle compile with the repository Luau compiler.
- The build is deterministic when run twice.
- No external dependency was installed.
- Distribution and example contain no require(script...) dependency.

## Unverified

Executor-hosted interaction, rendering, input capture, gamepad sinking, panel docking, and executor-specific storage behavior require a live executor and remain unverified in this workspace.
