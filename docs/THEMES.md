# Themes

Built-in names are resolved through SubUI.Themes. window:SetTheme("Obsidian") applies a built-in palette. Theme Studio edits a draft palette, applies it, and persists the edited token map through ConfigManager:SetCustomTheme.

Custom themes are restored when a profile workspace has theme = Custom and a validated customTheme.tokens table.
