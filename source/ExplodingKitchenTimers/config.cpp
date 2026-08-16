class CfgPatches
{
    class ExplodingKitchenTimers_Scripts
    {
        units[] = {};
        weapons[] = {};
        requiredVersion = 0.1;
        requiredAddons[] = {"DZ_Data"};
    };
};

class CfgMods
{
    class ExplodingKitchenTimers
    {
        dir = "ExplodingKitchenTimers";
        name = "Exploding Kitchen Timers";
        author = "Tut";
        version = "1.0.0";
        type = "mod";

        dependencies[] =
        {
            "World"
        };

        class defs
        {
            class worldScriptModule
            {
                value = "";
                files[] =
                {
                    "ExplodingKitchenTimers/Scripts/4_World"
                };
            };
        };
    };
};
