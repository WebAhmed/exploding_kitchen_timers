#define EXPLODING_KITCHEN_TIMERS_V1
#define EXPLODING_KITCHEN_TIMERS_TIMER_PERMISSIONS_V1
#define EXPLODING_KITCHEN_TIMERS_TIMER_PERMISSIONS_FIVE_SECOND_FUSE_V2

#ifdef SERVER
const int EXPLODING_KITCHEN_TIMERS_AUTHORIZED_FUSE_MILLISECONDS = 5000;

class ExplodingKitchenTimers_PermissionsConfig
{
    ref array<string> allowed_steam_ids = new array<string>;
}

class ExplodingKitchenTimers_Permissions
{
    protected static const string CONFIG_DIRECTORY = "$profile:ExplodingKitchenTimers";
    protected static const string CONFIG_PATH = "$profile:ExplodingKitchenTimers/permissions.json";

    protected static ref ExplodingKitchenTimers_PermissionsConfig m_Config;
    protected static bool m_LoadAttempted;

    protected static void Load()
    {
        if (m_LoadAttempted)
            return;

        m_LoadAttempted = true;
        m_Config = new ExplodingKitchenTimers_PermissionsConfig;

        if (!FileExist(CONFIG_PATH))
        {
            MakeDirectory(CONFIG_DIRECTORY);

            string saveError;
            if (!JsonFileLoader<ExplodingKitchenTimers_PermissionsConfig>.SaveFile(CONFIG_PATH, m_Config, saveError))
            {
                GetGame().AdminLog("[ExplodingKitchenTimers] ERROR: Could not create permissions.json: " + saveError);
                return;
            }

            GetGame().AdminLog("[ExplodingKitchenTimers] Created permissions.json with an empty allowlist; explosive arming is disabled.");
            return;
        }

        string loadError;
        if (!JsonFileLoader<ExplodingKitchenTimers_PermissionsConfig>.LoadFile(CONFIG_PATH, m_Config, loadError))
        {
            m_Config = new ExplodingKitchenTimers_PermissionsConfig;
            GetGame().AdminLog("[ExplodingKitchenTimers] ERROR: Could not load permissions.json; explosive arming is disabled: " + loadError);
            return;
        }

        if (!m_Config.allowed_steam_ids)
            m_Config.allowed_steam_ids = new array<string>;

        GetGame().AdminLog("[ExplodingKitchenTimers] Loaded " + m_Config.allowed_steam_ids.Count().ToString() + " allowed SteamID64 value(s).");
    }

    static bool IsAuthorized(PlayerBase player)
    {
        Load();

        if (!player || !m_Config || !m_Config.allowed_steam_ids)
            return false;

        PlayerIdentity identity = player.GetIdentity();
        if (!identity)
        {
            GetGame().AdminLog("[ExplodingKitchenTimers] Explosive arming denied: player identity is unavailable.");
            return false;
        }

        string steamId = identity.GetPlainId();
        steamId.TrimInPlace();

        if (steamId == string.Empty)
        {
            GetGame().AdminLog("[ExplodingKitchenTimers] Explosive arming denied: SteamID64 is unavailable.");
            return false;
        }

        foreach (string allowedSteamId : m_Config.allowed_steam_ids)
        {
            allowedSteamId.TrimInPlace();

            if (allowedSteamId == steamId)
            {
                GetGame().AdminLog("[ExplodingKitchenTimers] Explosive arming authorized for SteamID64 " + steamId + ".");
                return true;
            }
        }

        GetGame().AdminLog("[ExplodingKitchenTimers] Explosive arming denied for SteamID64 " + steamId + ".");
        return false;
    }
}

void ExplodingKitchenTimers_DetonateGrenade(M67Grenade grenade)
{
    if (grenade)
    {
        grenade.ActivateImmediate();
    }
}

void ExplodingKitchenTimers_CreateExplosion(vector position)
{
    Object grenadeObject = GetGame().CreateObject("M67Grenade", position, false, true, true);
    M67Grenade grenade = M67Grenade.Cast(grenadeObject);

    if (!grenade)
    {
        GetGame().AdminLog("[ExplodingKitchenTimers] ERROR: M67Grenade could not be created.");
        return;
    }

    GetGame().GetCallQueue(CALL_CATEGORY_SYSTEM).Call(ExplodingKitchenTimers_DetonateGrenade, grenade);
}

modded class KitchenTimer
{
    protected bool m_ExplodingKitchenTimersArmed;

    void ExplodingKitchenTimers_ApplyPermission(PlayerBase player)
    {
        GetGame().GetCallQueue(CALL_CATEGORY_SYSTEM).Remove(ExplodingKitchenTimers_DetonateIfArmed);
        m_ExplodingKitchenTimersArmed = IsAlarmOn() && ExplodingKitchenTimers_Permissions.IsAuthorized(player);

        if (!m_ExplodingKitchenTimersArmed)
            return;

        GetGame().AdminLog("[ExplodingKitchenTimers] Authorized KitchenTimer armed with a five-second fuse.");
        GetGame().GetCallQueue(CALL_CATEGORY_SYSTEM).CallLater(ExplodingKitchenTimers_DetonateIfArmed, EXPLODING_KITCHEN_TIMERS_AUTHORIZED_FUSE_MILLISECONDS, false);
    }

    void ExplodingKitchenTimers_DetonateIfArmed()
    {
        if (!m_ExplodingKitchenTimersArmed)
            return;

        m_ExplodingKitchenTimersArmed = false;
        vector explosionPosition = GetPosition();

        GetGame().AdminLog("[ExplodingKitchenTimers] Authorized five-second fuse expired; detonating.");
        Delete();
        GetGame().GetCallQueue(CALL_CATEGORY_SYSTEM).Call(ExplodingKitchenTimers_CreateExplosion, explosionPosition);
    }

    override void TurnOff()
    {
        GetGame().GetCallQueue(CALL_CATEGORY_SYSTEM).Remove(ExplodingKitchenTimers_DetonateIfArmed);
        super.TurnOff();
        m_ExplodingKitchenTimersArmed = false;
    }

    override protected void OnRingingStartServer()
    {
        super.OnRingingStartServer();

        if (!m_ExplodingKitchenTimersArmed)
        {
            GetGame().AdminLog("[ExplodingKitchenTimers] KitchenTimer expired without explosive authorization; ringing normally.");
        }
    }
}

modded class ActionSetKitchenTimer
{
    override void OnEndServer(ActionData action_data)
    {
        super.OnEndServer(action_data);

        KitchenTimer timer = KitchenTimer.Cast(action_data.m_MainItem);
        if (timer)
            timer.ExplodingKitchenTimers_ApplyPermission(action_data.m_Player);
    }
}
#endif
