// init code to be executed form the module OnClientEnter script
// this only works reliably after a server restart, so it checks
// and runs in the start area only

//#include "x3_inc_horse"
#include "wog_horse_inc"

void doit()
{
    object oPC = OBJECT_SELF;

    // if ELC is enabled, the PC will lose their old skin, so
    // create and equip a new skin
    if ( !GetHasSkin(oPC) )
        SKIN_SupportGetSkin(oPC);

    // copy saved vars from whistle to the skin, just in case
    if (GetLocalInt(GetModule(), "HORSE_ELC_HACK"))
    {
        object whistle = GetItemPossessedBy(oPC, "wog_horsewhistle");
        if ( GetIsObjectValid(whistle) )
            CopyVarsToSkin(oPC, whistle);
    }

    // check and add horse menu for pre-1.69 chars that don't have it
    // this adds an itemprop to the skin
    if ( !GetHasFeat(FEAT_HORSE_MENU,oPC) )
    {
        DebugMessage("[wog_horse_init] HorseAddHorseMenu: " + GetName(oPC));
        HorseAddHorseMenu(oPC);
    }

    // check and restore mounted effects
    if (HorseGetIsMounted(oPC))
    {
        DebugMessage("[wog_horse_init] mounted: " + GetName(oPC) + "  - wog_mount_post");
        ExecuteScript("wog_mount_post", oPC);
    }
    else if (482 <= GetAppearanceType(oPC) && GetAppearanceType(oPC) <= 495)
    {
        // restore default appearance, just in case
        DebugMessage("[wog_horse_init] not mounted: " + GetName(oPC) + " - HorseIfNotDefaultAppearanceChange");
        HorseIfNotDefaultAppearanceChange(oPC);
    }
    // pre-cache horse animations for player
    HorsePreloadAnimations(oPC);
}

void main()
{
    // appear to need a small delay so that skin is available
    // in the module onenter script

    int hid = GetLocalInt(GetModule(), "HORSE_INIT_DELAY");
    float dt = IntToFloat(hid);
    DebugMessage("[wog_horse_init] delay = " + FloatToString(dt));
    if ( GetIsDM(OBJECT_SELF) )
        return;
    if ( !GetIsPC(OBJECT_SELF) )
        return;
    DelayCommand(dt, doit());
}
