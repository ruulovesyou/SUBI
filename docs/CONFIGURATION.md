# Configuration

Configuration is profile-based and debounced. SaveNow and Flush finish pending writes before autoload settings mutate. Explicit ReloadProfile applies the profile with callbacks enabled.

Workspace data includes theme, scale, density, selected tab, favorites, and custom theme tokens. Storage paths are validated by the storage guardian. Use a user-provided storage adapter through SubUI:SetStorageAdapter.
