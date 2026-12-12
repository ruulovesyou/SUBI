# Compatibility

Static verification runs with the Luau compiler bundled in the repository tooling. Runtime verification requires Roblox services such as UserInputService, ContextActionService, TweenService, GUI instances, and a storage adapter.

The standalone bundle is designed for the same Luau runtime assumptions as the source hierarchy. Executor-specific service availability is probed and guarded. No game-specific automation is included.
