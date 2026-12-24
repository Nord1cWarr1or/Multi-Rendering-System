/* Multi-Rendering System
 *
 * Original plugin and API: Subb98, thanks: PRoSToTeM@ for consultations
 * https://github.com/Subb98/Multi-Rendering-System
 * ReAPI version: Nordic Warrior
 */

#include <amxmodx>
#include <reapi>
#include <multirendering>

#pragma semicolon 1

public stock const PluginName[]        = "Multi-Rendering System";
public stock const PluginVersion[]     = "1.0.0";
public stock const PluginAuthor[]      = "Subb98/Nordic Warrior";
public stock const PluginURL[]         = "https://github.com/Nord1cWarr1or/Multi-Rendering-System";
public stock const PluginDescription[] = "Stack of player renderings shared between plugins";

enum _:Rendering {
    Rendering_Index,
    Rendering_Fx,
    Float: Rendering_Red,
    Float: Rendering_Green,
    Float: Rendering_Blue,
    Rendering_Mode,
    Float: Rendering_Amount
};

new Array: renderings[MAX_PLAYERS + 1];

public plugin_init() {
    if (get_amxx_verint() < 1100) {
        register_plugin(PluginName, PluginVersion, PluginAuthor);
    }

    for (new player = 1; player <= MaxClients; ++player) {
        renderings[player] = ArrayCreate(Rendering);
    }
}

public client_putinserver(player) {
    if (!is_user_hltv(player)) {
        ArrayClear(renderings[player]);
    }
}

public plugin_natives() {
    register_library("multirendering");
    register_native("add_user_rendering", "native_add_user_rendering");
    register_native("remove_user_rendering", "native_remove_user_rendering");
}

public native_add_user_rendering(const plugin_id, const num_params) {
    enum {
        arg_player = 1,
        arg_index,
        arg_fx,
        arg_red,
        arg_green,
        arg_blue,
        arg_mode,
        arg_amount
    };

    new player = get_param(arg_player);

    if (!validate_player(player)) {
        return R_INDEX_NULL;
    }

    new index = get_param_byref(arg_index);

    if (index != R_INDEX_NULL) {
        delete_rendering(player, index);
    }

    new rendering[Rendering];
    rendering[Rendering_Fx] = get_param(arg_fx);
    rendering[Rendering_Red] = get_param_f(arg_red);
    rendering[Rendering_Green] = get_param_f(arg_green);
    rendering[Rendering_Blue] = get_param_f(arg_blue);
    rendering[Rendering_Mode] = get_param(arg_mode);
    rendering[Rendering_Amount] = get_param_f(arg_amount);

    apply_rendering(player, rendering);

    static last_index;
    rendering[Rendering_Index] = ++last_index;

    ArrayPushArray(renderings[player], rendering);
    set_param_byref(arg_index, last_index);

    return last_index;
}

public native_remove_user_rendering(const plugin_id, const num_params) {
    enum {
        arg_player = 1,
        arg_index
    };

    new player = get_param(arg_player);

    if (!validate_player(player) || !delete_rendering(player, get_param_byref(arg_index))) {
        return INVALID_HANDLE;
    }

    new size = ArraySize(renderings[player]);

    if (size) {
        new rendering[Rendering];
        ArrayGetArray(renderings[player], size - 1, rendering);
        apply_rendering(player, rendering);
    } else {
        reset_rendering(player);
    }

    set_param_byref(arg_index, R_INDEX_NULL);

    return R_INDEX_NULL;
}

public plugin_end() {
    for (new player = 1; player <= MaxClients; ++player) {
        ArrayDestroy(renderings[player]);
    }
}

bool: validate_player(const player) {
    if (1 <= player <= MaxClients) {
        return true;
    }

    log_error(AMX_ERR_NATIVE, "Player out of range (%d)", player);
    return false;
}

bool: delete_rendering(const player, const index) {
    new position = ArrayFindValue(renderings[player], index);

    if (position == -1) {
        return false;
    }

    ArrayDeleteItem(renderings[player], position);
    return true;
}

apply_rendering(const player, const rendering[Rendering]) {
    new Float: color[3];
    color[0] = rendering[Rendering_Red];
    color[1] = rendering[Rendering_Green];
    color[2] = rendering[Rendering_Blue];

    set_entvar(player, var_renderfx, rendering[Rendering_Fx]);
    set_entvar(player, var_rendercolor, color);
    set_entvar(player, var_rendermode, rendering[Rendering_Mode]);
    set_entvar(player, var_renderamt, rendering[Rendering_Amount]);
}

reset_rendering(const player) {
    new rendering[Rendering];
    rendering[Rendering_Fx] = kRenderFxNone;
    rendering[Rendering_Red] = 255.0;
    rendering[Rendering_Green] = 255.0;
    rendering[Rendering_Blue] = 255.0;
    rendering[Rendering_Mode] = kRenderNormal;
    rendering[Rendering_Amount] = 16.0;

    apply_rendering(player, rendering);
}

stock get_amxx_verint() {
    new buffer[16];
    get_amxx_verstring(buffer, charsmax(buffer));

    if (strfind(buffer, "1.10.0") != -1) {
        return 1100;
    } else if (strfind(buffer, "1.9.0") != -1) {
        return 190;
    } else if (strfind(buffer, "1.8.3") != -1) {
        return 183;
    } else if (strfind(buffer, "1.8.2") != -1) {
        return 182;
    }

    return 0;
}
