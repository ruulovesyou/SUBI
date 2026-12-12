# Getting started

1. Require src/init.lua from a Roblox ModuleScript hierarchy, or require dist/SubUI.lua from the generated bundle.
2. Create a window with SubUI:CreateWindow.
3. Create a tab and group, then add controls with CreateToggle, CreateSlider, CreateDropdown, or the integrated controls.
4. Assign stable Flag values when a control should participate in config persistence.
5. Call window:Destroy() when the owning UI lifecycle ends.

Build the bundle with pwsh -File scripts/build.ps1.
