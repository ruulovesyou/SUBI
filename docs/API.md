# API

## Root

The executor bootstrap compiles the self-contained bundle with loadstring. SubUI:CreateWindow(props), SubUI:SetFlag(flag, value), SubUI:GetFlag(flag), SubUI:Notify(props), SubUI:SaveConfig(name), and SubUI:LoadConfig(name) are the primary entry points.

## Window

Windows expose CreateTab, Set, Get, On, SetTheme, SetScale, SetDensity, config helpers, diagnostics, and Destroy.

## Utilities

SubUI.Utility exposes ConfigManager, ComponentDescriptor, FocusNavigator, InputModality, PanelManager, UIDiagnostics, Units, and UpdateManager.

For executor-side input troubleshooting, pass `DebugInput = true` to `CreateWindow`. The returned window exposes `CollectInputDiagnostics()` and `SetInputDiagnosticsEnabled(enabled)`. The trace records focus, input events, cursor-independent text lengths, hitbox geometry, ZIndex, Interactable, and overlay state without recording field contents.
