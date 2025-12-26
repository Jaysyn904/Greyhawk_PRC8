#include "_mod_include"

// generate treasure for chest containing Wave
void main()
{
    object chest = OBJECT_SELF;
    object pc = GetLastOpenedBy();

    int t = GetAbsoluteHour();
    int dt = t - GetLocalInt(chest, "LastLooted");
    if (dbg) PrintString("[wpm_crab_open] crab chest last looted " + IntToString(dt) + " hours ago");
    if ( dt < 72 )
        return; // no loot

    ExecuteScript("x2_02_medium", OBJECT_SELF);
    int create = TRUE;
    if ( GetIsObjectValid(GetItemPossessedBy(pc, "wpm_wave")) )
    {
        create = FALSE;
        if (dbg) PrintString("[wpm_om_open] character " + GetName(pc) + " already has Wave - not creating");
    }
    else if ( GetIsObjectValid(GetNearestObjectByTag("wpm_wave")) )
    {
        create = FALSE;
        if (dbg) PrintString("[wpm_om_open] found Wave nearby - not creating");
    }
    if (create)
    {
        object item = CreateItemOnObject("wpm_wave", chest);
        if ( dbg && GetIsObjectValid(item))
            PrintString("[wpm_p2c_init] created Wave");
    }
    SetLocalInt(OBJECT_SELF, "LastLooted", t);
}
