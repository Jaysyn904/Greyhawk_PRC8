#include "_mod_include"

void main()
{
    object chest = OBJECT_SELF;
    object pc = GetLastOpenedBy();

    int t = GetAbsoluteHour();
    int dt = t - GetLocalInt(chest, "LastLooted");
    if (dbg) PrintString("[wpm_om_open] ogre mage chest last looted " + IntToString(dt) + " hours ago");
    if ( dt < 72 )
        return; // no loot

    ExecuteScript("x2_02_medium", OBJECT_SELF);
    int create = TRUE;

    if ( GetIsObjectValid(GetItemPossessedBy(pc, "wpm_blackrazor")) )
    {
        create = FALSE;
        if (dbg) PrintString("[wpm_om_open] character " + GetName(pc) + " already has Blackrazor - not creating");
    }
    else if ( GetIsObjectValid(GetNearestObjectByTag("wpm_blackrazor")) )
    {
        create = FALSE;
        if (dbg) PrintString("[wpm_om_open] found Blackrazor nearby - not creating");
    }
    if (create)
    {
        object item = CreateItemOnObject("wpm_blackrazor", chest);
        if ( dbg && GetIsObjectValid(item))
            PrintString("[wpm_om_open] created Blackrazor");
    }

    SetLocalInt(OBJECT_SELF, "LastLooted", t);
}
