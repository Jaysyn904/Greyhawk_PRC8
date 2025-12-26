// This is a generic script, calling GetLastHostileActor() instead of the event-sepcific command.
#include "nw_i0_generic"

void main()
{
    object oSelf = OBJECT_SELF;
    object oTarget;
    object oSpawn;
    effect eVFX;

    // Get the creature who triggered this event.
    object oPC = GetLastHostileActor();

    // Only fire once.
    if ( GetLocalInt(GetModule(), "DO_ONCE__" + GetTag(OBJECT_SELF)) )
        return;
    SetLocalInt(GetModule(), "DO_ONCE__" + GetTag(OBJECT_SELF), TRUE);

    // Spawn "dmw_obsiddragon".
    eVFX = EffectVisualEffect(VFX_FNF_SUMMONDRAGON);
    oTarget = GetWaypointByTag("dmw_obsiddrag_wp");
    oSpawn = CreateObject(OBJECT_TYPE_CREATURE, "dmw_obsiddragon", GetLocation(oTarget));
    AssignCommand(oSpawn, DetermineCombatRound(oPC));
    DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oSpawn));

    // Have us perform a sequence of actions.
    ActionSpeakString("Fool! You dare attack me? Now you die!", TALKVOLUME_SHOUT);

    // Destroy an object (not fully effective until this script ends).

    eVFX = EffectVisualEffect(472);
    DelayCommand(2.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oSelf));
    DelayCommand(2.0, DestroyObject(oSelf, 3.0));
}

