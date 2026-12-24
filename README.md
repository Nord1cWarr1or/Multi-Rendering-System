# Multi-Rendering System
Multi-Rendering System is an [AMX Mod X](https://github.com/alliedmodders/amxmodx) plugin that resolves conflicts between plugins which change player rendering. Each player has a stack of renderings: a plugin adds its own entry and removes only it, and the previous one is restored. Plugins must use the natives below instead of `set_user_rendering` and `set_entvar`.

This is a [ReAPI](https://github.com/rehlds/ReAPI) rewrite of the [original plugin by Subb98](https://github.com/Subb98/Multi-Rendering-System). Colors and amount are `Float`.

## Requirements
- AMX Mod X (tested on 1.10)
- ReGameDLL_CS and ReAPI

The plugin should be listed at the top of `plugins.ini`: it clears a player's stack in `client_putinserver`.

## API
```c
/* The rendering is put on top of the player's stack and applied immediately.
 * Assigns a unique index to it and returns it (also written to r_index).
 * If r_index is not R_INDEX_NULL, the entry with that index is removed from the stack first. */
native add_user_rendering(const id, &r_index, const fx = kRenderFxNone, const Float:r = 255.0, const Float:g = 255.0, const Float:b = 255.0, const render = kRenderNormal, const Float:amount = 16.0);

/* The player gets the rendering from the top of the stack, or the default one if the stack is empty.
 * In success, R_INDEX_NULL is written to r_index and returned.
 * In failure, returns -1 (INVALID_HANDLE), r_index is not changed. */
native remove_user_rendering(const id, &r_index);
```
