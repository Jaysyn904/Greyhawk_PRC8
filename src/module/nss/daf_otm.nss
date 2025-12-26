
#include "_mod_include"
const string TAG_PRESENT = "WP_otmPresent";
const string TAG_PAST = "WP_otmPast";

void main()
{
    object o = OBJECT_SELF;

    PrintString("[daf_otm] container: " + GetTag(o));

    // flush container, check for suitable item
    object item = GetFirstItemInInventory(o);
    int ok = FALSE;
    while ( GetIsObjectValid(item) )
    {
        ForceDestroyObject(item);
        // TODO: verify item
        ok = TRUE;
        item = GetNextItemInInventory(o);
    }

    if (!ok)
        return;

    object dest;
    if (GetTag(o) == TAG_PRESENT)
        dest = GetObjectByTag(TAG_PAST);
    else if (GetTag(o) == TAG_PAST)
        dest = GetObjectByTag(TAG_PRESENT);
    if ( !GetIsObjectValid(dest) )
    {
        PrintString("[daf_otm] failed to find destination waypoint");
        return;
    }

    object nearPC = GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR,PLAYER_CHAR_IS_PC);
    PrintString("[daf_otm] nearPC: " + GetName(nearPC));
    // TODO: loop over all party members (maybe creatures in area?)
    object pc = nearPC;

    AssignCommand(pc, ClearAllActions());
    AssignCommand(pc, ActionJumpToObject(dest));
}
