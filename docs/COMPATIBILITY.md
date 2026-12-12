# Compatibility

SubUI targets Lua/Luau executors, not Roblox Studio ModuleScript loading. The bootstrap uses loadstring and supports local readfile bundles plus GitHub HTTP loading. Static verification runs with the Luau compiler bundled in the repository tooling. Runtime verification requires executor-provided Roblox services such as UserInputService, ContextActionService, TweenService, GUI instances, and a storage adapter.

The standalone bundle is designed for the same Luau runtime assumptions as the source hierarchy. Executor-specific service availability is probed and guarded. No game-specific automation is included.
