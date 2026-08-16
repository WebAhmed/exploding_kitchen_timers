#define EXPLODING_KITCHEN_TIMERS_V1

#ifdef SERVER
modded class KitchenTimer
{
    override protected void OnRingingStartServer()
    {
        super.OnRingingStartServer();
        GetGame().AdminLog("[ExplodingKitchenTimers] KitchenTimer expired.");
    }
}
#endif
