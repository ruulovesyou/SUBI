# Getting started

1. Run the executor loader in example.lua, or read main.lua and execute it with loadstring. The loader uses dev/main.lua first, then falls back to a local file only when the remote load fails. Set SUBUI_LOCAL_BUNDLE explicitly to force an injected local bundle. dist/SubUI.lua is the equivalent generated artifact.
2. Create a window with SubUI:CreateWindow.
3. Create a tab and group, then add controls with CreateToggle, CreateSlider, CreateDropdown, or the integrated controls.
4. Assign stable Flag values when a control should participate in config persistence.
5. Call window:Destroy() when the owning UI lifecycle ends.

Build the bundle with pwsh -File scripts/build.ps1. Do not use require(script.Parent...) or mount the source tree as a Roblox Studio ModuleScript package.
