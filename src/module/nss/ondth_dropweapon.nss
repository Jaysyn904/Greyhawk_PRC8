//:://////////////////////////////////////////////////
//:: NW_C2_DEFAULT7
/*
  Default OnDeath event handler for NPCs.

  Adjusts killer's alignment if appropriate and
  alerts allies to our death.

  Updated to create a random weapon for the creature
  to drop.
  by Merle (merle.nwn@gmail.com)
  Last updaed: May 10, 2006

 */
//:://////////////////////////////////////////////////
//:: Copyright (c) 2002 Floodgate Entertainment
//:: Created By: Naomi Novik
//:: Created On: 12/22/2002
//:://////////////////////////////////////////////////

#include "x2_inc_compon"
#include "x0_i0_spawncond"
#include "mrl_weapongen"

void main()
{
    int nClass = GetLevelByClass(CLASS_TYPE_COMMONER);
    int nAlign = GetAlignmentGoodEvil(OBJECT_SELF);
    object oKiller = GetLastKiller();

    // If we're a good/neutral commoner,
    // adjust the killer's alignment evil
    if(nClass > 0 && (nAlign == ALIGNMENT_GOOD || nAlign == ALIGNMENT_NEUTRAL))
    {
        AdjustAlignment(oKiller, ALIGNMENT_EVIL, 5);
    }

    // Call to allies to let them know we're dead
    SpeakString("NW_I_AM_DEAD", TALKVOLUME_SILENT_TALK);

    //Shout Attack my target, only works with the On Spawn In setup
    SpeakString("NW_ATTACK_MY_TARGET", TALKVOLUME_SILENT_TALK);

    // NOTE: the OnDeath user-defined event does not
    // trigger reliably and should probably be removed
    if(GetSpawnInCondition(NW_FLAG_DEATH_EVENT))
    {
         SignalEvent(OBJECT_SELF, EventUserDefined(1007));
    }
    craft_drop_items(oKiller);

    // Create a random weapon for the creature to drop
    // The item will have feats appropriate to the PC, and the level
    // requirement range will be from this monster's hit dice (at least
    // 1) to the PC's level plus 1.
    // Added by Merle (merle.nwn@gmail.com)
    // Last updated: May 10, 2006
    object oWeapon;
    while (GetIsObjectValid(GetMaster(oKiller))) {
        oKiller = GetMaster(oKiller);
    }
    debug("Last PC is " + GetName(oKiller));

    if (GetIsPC(oKiller)) {
        debug(GetName(oKiller) + " is a PC.");
        int nBottomLevel = GetHitDice(OBJECT_SELF);
        int nTopLevel = GetHitDice(OBJECT_SELF) + 1 + Random(3);
        if (nBottomLevel < 1) {
            nBottomLevel = 1;
        }
        oWeapon = CreateRandomWeapon(OBJECT_SELF, oKiller, FEAT_CHECK_YES, LEVEL_CHECK_STATIC, nBottomLevel, nTopLevel);
    } else {
        debug(GetName(oKiller) + " is not a PC.");
    }
    SetDroppableFlag(oWeapon, TRUE);
	ExecuteScript("prc_npc_death", OBJECT_SELF);
}
