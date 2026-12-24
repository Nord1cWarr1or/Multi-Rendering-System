/* Multi-Rendering System (ReAPI version) */

#if defined _multirendering_included
    #endinput
#endif

#define _multirendering_included

const R_INDEX_NULL = 0; // don't modify!

/* Sets rendering for player's model
 * The rendering is put on top of the player's stack and applied immediately.
 * Assigns a unique index to it and returns it (also written to r_index).
 * If r_index is not R_INDEX_NULL, the entry with that index is removed from the stack first.
 * Usage example: add_user_rendering(id, g_index[id], kRenderFxGlowShell, 0.0, 100.0, 200.0, kRenderGlow, 10.0); */
native add_user_rendering(const id, &r_index, const fx = kRenderFxNone, const Float:r = 255.0, const Float:g = 255.0, const Float:b = 255.0, const render = kRenderNormal, const Float:amount = 16.0);

/* Removes rendering by unique index
 * The player gets the rendering from the top of the stack, or the default one if the stack is empty.
 * In success, R_INDEX_NULL is written to r_index and returned
 * In failure, returns -1 (INVALID_HANDLE), r_index is not changed
 * Usage example: remove_user_rendering(id, g_index[id]); */
native remove_user_rendering(const id, &r_index);
