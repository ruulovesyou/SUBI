# SubUI v2 contributor guide

Keep the public SubUI, Window, Tab, and Group APIs backward compatible. New controls must register through the shared registry and honor Persist = false.

Use the recovery baseline branch for rollback. Work on dev, write a failing regression before a repair, run pwsh -File tests/regressions.ps1, then run pwsh -File scripts/build.ps1. Do not add dependencies without explicit approval. Do not automate game actions.

Before publishing, run the static compiler, inspect git diff --check, rebuild twice for deterministic output, and document any runtime checks that cannot run outside Roblox.
