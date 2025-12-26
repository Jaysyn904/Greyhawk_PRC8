//Put this script OnExit

// Safety check in case the PC decides to escape from the conversation that
// was started OnEnter.

#include "nw_i0_generic"
#include "x0_i0_position"

// To be called on delay, makes sure oAttacker attacks oTarget.
// Also plays a battle cry.
void AttackWrapper(object oAttacker, object oTarget);

void main()
{
    object oPC = GetExitingObject();

    // Abort if oPC is not a PC.
    // Also abort for DMs because Fiordun-taro likes DMs. :)
    // (DM possessed creatures can still trigger this.)
    if ( !GetIsPC(oPC)  ||  GetIsDM(oPC) )
        return;

    // Abort if oPC might be heading back to the cave.
    // NOTE: This requires the trigger to be sizable, overlapping the edges
    // of the walkable area.
    // (Current measurement of the largest distance from the cave exit to
    // the near edge of the trigger is about 30.0.)
    if ( GetDistanceBetween(oPC, GetObjectByTag("GnarleyForestTreeExit")) < 40.0 )
        return;

    // Only react to someone carrying an egg.
    if ( GetItemPossessedBy(oPC, "DMW_DragonEggItem") == OBJECT_INVALID )
        return;

    // See if Fiordun-taro is still around (was not talked into leaving without
    // the eggs).
    object oDragon = GetNearestObjectByTag("dmw_fiorduntaro");
    if ( GetArea(oDragon) != GetArea(OBJECT_SELF) )
        return;

    // OK, so this impudent PC decided to steal eggs. They will die!

    // Well, first make sure we're not already fighting for eggs.
    if ( GetIsInCombat(oDragon)  &&
         GetItemPossessedBy(GetAttackTarget(oDragon), "DMW_DragonEggItem") != OBJECT_INVALID )
        return;
    // Also make sure we're not already in transit/hunting.
    if ( GetLocalInt(oDragon, "I_am_in_transit")  ||  GetLocalInt(oDragon, "I_am_hunting") )
        return;

    // This will interrupt anything else, including conversations and combat,
    // but we must defend the eggs!
    AssignCommand(oDragon, ClearAllActions());
    float fFacing = GetFacing(oPC);
    location lMoveTo = GenerateNewLocation(oPC, DISTANCE_HUGE, fFacing, GetOppositeDirection(fFacing));
    // Move, cutting off oPC's path. This should also give a nice flying in animation.
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectDisappearAppear(lMoveTo), oDragon, 4.0);
    // Attack!
    DelayCommand(5.0, AttackWrapper(oDragon, oPC));
    // Prevent this script from double-firing.
    SetLocalInt(oDragon, "I_am_in_transit", TRUE);
    DelayCommand(5.1, DeleteLocalInt(oDragon, "I_am_in_transit"));
}

// Used because the place where the dragon appears is determined by the PC's
// location 4 seconds before the dragon appears. This could be way off for
// *cough* monks *cough*, and I'd think a dragon would have better aim.
void AttackWrapper(object oAttacker, object oTarget)
{
    // If the target left the area, we failed.
    if ( GetArea(oTarget) != GetArea(oAttacker) )
    {
        DeleteLocalInt(oAttacker, "I_am_hunting");
        return;
    }

    // See if the target is rather far away.
    if ( GetDistanceBetween(oAttacker, oTarget) > DISTANCE_HUGE + DISTANCE_MEDIUM)
    {
        // Flag that we are in the attack wrapper.
        SetLocalInt(oAttacker, "I_am_hunting", TRUE);

        // Get closer. Immediately. We already tried looking nice and it failed.
        AssignCommand(oAttacker, JumpToObject(oTarget));
        DelayCommand(1.0, AttackWrapper(oAttacker, oTarget));
        return;
    }

    // Attack!
    SetIsTemporaryEnemy(oTarget, oAttacker);
    PlayVoiceChat(VOICE_CHAT_BATTLECRY3, oAttacker);
    AssignCommand(oAttacker, ActionAttack(oTarget));
    AssignCommand(oAttacker, DetermineCombatRound(oTarget));

    // Flag that we are out of the attack wrapper.
    DeleteLocalInt(oAttacker, "I_am_hunting");
}

