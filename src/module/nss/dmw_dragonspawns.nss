// dmw_dragonspawns

/* Modified to add a party-wide do-once check, and to avoid double-spawns.
   -- The Krit */

#include "nw_i0_plot"
#include "x0_i0_position"

void main()
{
    object oPC = GetEnteringObject();

    // Abort if oPC is not a PC.
    // Also abort for DMs so they don't inadvertantly spoil the surprise.
    // (DM possessed creatures can still trigger this.)
    if ( !GetIsPC(oPC)  ||  GetIsDM(oPC) )
        return;

    // Abort if oPC might be returning to the area after a server reset.
    // NOTE: This requires the trigger to be sizable, overlapping the edges
    // of the walkable area.
    // (Current measurement of the largest distance from the cave exit to
    // the near edge of the trigger is about 30.0.)
    if ( GetDistanceBetween(oPC, GetObjectByTag("GnarleyForestTreeExit")) > 40.0 )
        return;

    // Only react once per party.
    if ( GetPLocalInt(oPC, GetTag(OBJECT_SELF)) )
        return;

    // Only react if oPC possesses an egg.
    if ( GetItemPossessedBy(oPC, "DMW_DragonEggItem") == OBJECT_INVALID )
        return;

    // See if an old spawn already exists.
    object oSpawn = GetNearestObjectByTag("dmw_fiorduntaro");
    if ( GetArea(oSpawn) != GetArea(OBJECT_SELF) )
    {
        // Bring in Big Red.
        oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "dmw_fiorduntaro",
                              GetOppositeLocation(oPC));
        DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_INSTANT,
                              EffectVisualEffect(VFX_FNF_SUMMONDRAGON), oSpawn));
    }
    // Don't interrupt conversation, combat, or hunting.
    else if ( GetCurrentAction(oSpawn) == ACTION_DIALOGOBJECT  ||
              IsInConversation(oSpawn)  ||  GetIsInCombat(oSpawn)  ||
              GetLocalInt(oSpawn, "I_am_in_transit")  ||
              GetLocalInt(oSpawn, "I_am_hunting") )
        return;

    // Start the conversation.
    AssignCommand(oSpawn, ActionStartConversation(oPC));
    // Flag this conversation as having occurred for this party.
    SetPLocalInt(oPC, GetTag(OBJECT_SELF), TRUE);
}
