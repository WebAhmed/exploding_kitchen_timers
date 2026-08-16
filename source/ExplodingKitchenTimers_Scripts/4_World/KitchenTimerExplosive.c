#define EXPLODING_KITCHEN_TIMERS_V1

#ifdef SERVER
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
    override protected void OnRingingStartServer()
    {
        super.OnRingingStartServer();
        vector explosionPosition = GetPosition();

        GetGame().AdminLog("[ExplodingKitchenTimers] KitchenTimer expired; detonating.");
        Delete();
        GetGame().GetCallQueue(CALL_CATEGORY_SYSTEM).Call(ExplodingKitchenTimers_CreateExplosion, explosionPosition);
    }
}
#endif
