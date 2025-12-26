// script to handle noc_deathkit (aka Emergency kit)
// features when a PC dies and respawns
#include "_mod_include"
#include "x0_i0_position"

void doDrop(object pc);
void doRecover(object pc);

void main()
{
    object pc = OBJECT_SELF;
    int dead = GetLocalInt(pc, "noc_deathkit_dead");
    if (dead)
        doDrop(pc);
    else
        doRecover(pc);
}

// copied from HC_NPCCorpse_GetLocationForCorpse in hc_inc_npccorpse
location getKitLocation(object oBody)
{
    vector vBody = GetPosition(oBody);
    float fZ = vBody.z + 0.1; // above corpse so it is easily accessible
    return Location(GetArea(oBody), Vector(vBody.x, vBody.y, fZ), 0.0);
}


// create an invisible placeable object and drop all the items
// in the Emergency Kit into it
void doDrop(object pc)
{
    object kit = GetItemPossessedBy(pc, "noc_deathkit");
    if ( !GetIsObjectValid(kit) )
        return;

    object dest;
    object item = GetFirstItemInInventory(kit);
    while ( GetIsObjectValid(item) )
    {
        if ( GetPlotFlag(item) || !GetDroppableFlag(item) )
        {
            SendMessageToPC(pc, "Cannot transfer " + GetName(item)
                + " to dropped emergency kit");
        }
        else
        {
            if ( !GetIsObjectValid(dest) ) // lazy create
            {
                dest = CreateObject(OBJECT_TYPE_PLACEABLE, "noc_deathkit_plc",
                    getKitLocation(pc));
                if ( !GetIsObjectValid(dest) )
                {
                    SendMessageToPC(pc, "Failed to create dropped emergency kit - please report bug");
                    return;
                }
                SetName(dest, "Emergency Kit (" + GetName(pc) + ")");
            }
            SetLocalInt(item, "noc_deathkit_drop", TRUE);
            CopyItem(item, dest, TRUE);
            ForceDestroyObject(item, 0.0f);
        }
        item = GetNextItemInInventory(kit);
    }
    SetLocalObject(pc, "noc_deathkit_plc", dest);
}

// recover dropped items from the invisible placeable and
// then destroy it
void doRecover(object pc)
{
    object kit = GetItemPossessedBy(pc, "noc_deathkit");
    if ( !GetIsObjectValid(kit) ) // no kit
        return;

    object src = GetLocalObject(pc, "noc_deathkit_plc");
    if ( !GetIsObjectValid(src) ) // drop kit was never created
        return;

    object item = GetFirstItemInInventory(src);
    int empty = TRUE;
    while ( GetIsObjectValid(item) )
    {
        if ( GetLocalInt(item, "noc_deathkit_drop") )
        {
            DeleteLocalInt(item, "noc_deathkit_drop");
            CopyItem(item, kit, TRUE);
            ForceDestroyObject(item, 0.0f);
        }
        else
        {
            SendMessageToPC(pc, "Cannot transfer " + GetName(item)
                + " to emergency kit");
            empty = FALSE;
        }
        item = GetNextItemInInventory(src);
    }
    DeleteLocalObject(pc, "noc_deathkit_plc");
    if (empty)
        AssignCommand(GetModule(), ForceDestroyObject(src, 2.0f));
}
