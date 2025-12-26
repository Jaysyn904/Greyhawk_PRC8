// Handles the PC bullrushing the heavy curtain in Inverness.


#include "tk_utils"


// Does the jump to the other side of the curtain.
// Assign this to whoever is to jump.
void JumpThroughCurtain(object oTarget, vector vFacingPoint);


void main()
{
    object oPC = GetPCSpeaker();

    // This is a bullrush. Tough to do stealthily, or while looking around.
    SetActionMode(oPC, ACTION_MODE_STEALTH, FALSE);
    SetActionMode(oPC, ACTION_MODE_DETECT, FALSE);

    // Some descriptive text for our party-mates.
    FloatingTextStringOnCreature(GetName(oPC) + " charges at the curtain.", oPC, TRUE);

    // Special strength check to see if we get through.
    // Auto-success on 1 (rolling low is good -- first-edition-style check).
    int nChargeRoll = d6();
    if ( nChargeRoll > GetAbilityModifier(ABILITY_STRENGTH, oPC)  &&
         nChargeRoll != 1 )
    {
        // Failed the strength check.
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(d6(), DAMAGE_TYPE_BLUDGEONING), oPC);
        ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectKnockdown(), oPC, 5.0f);
        FloatingTextStringOnCreature("Ouch! Your strength has failed you!  In fact, that attempt almost knocked you out...", oPC, FALSE);
    }
    else
    {
        // Passed the strength check.
        int nSide = GetLocalInt(oPC, "CurtainSide");
        string sOtherSide = IntToString(nSide%2 + 1); // 2 becomes "1" and 1 becomes "2".
        object oOtherSide  = GetNearestObjectByTag("TriggerCurtain" + sOtherSide);
        object oTarget     = GetNearestObjectByTag("WP_Curtain" + sOtherSide);
        object oSpawnPoint = GetNearestObjectByTag("WP_Curtain" + sOtherSide + "Face");
        location lSpawnPoint = GetLocation(oSpawnPoint);
        vector vFacingPoint = GetPositionFromLocation(lSpawnPoint);

        // PC and associates jump to the other side.
        AssignCommand(oPC, JumpThroughCurtain(oTarget, vFacingPoint));
        DelayCommand(0.40, AssignCommand(GetAssociate(ASSOCIATE_TYPE_ANIMALCOMPANION, oPC), JumpThroughCurtain(oTarget, vFacingPoint)));
        DelayCommand(0.45, AssignCommand(GetAssociate(ASSOCIATE_TYPE_DOMINATED, oPC),       JumpThroughCurtain(oTarget, vFacingPoint)));
        DelayCommand(0.50, AssignCommand(GetAssociate(ASSOCIATE_TYPE_FAMILIAR, oPC),        JumpThroughCurtain(oTarget, vFacingPoint)));
        DelayCommand(0.55, AssignCommand(GetAssociate(ASSOCIATE_TYPE_SUMMONED, oPC),        JumpThroughCurtain(oTarget, vFacingPoint)));
        // Multiple henchman support.
        int nHench = 1;
        object oHench = GetHenchman(oPC, 1);
        while ( oHench != OBJECT_INVALID )
        {
            DelayCommand(0.60, AssignCommand(oHench, JumpThroughCurtain(oTarget, vFacingPoint)));
            oHench = GetHenchman(oPC, ++nHench);
        }

        // Make sure no one is on the other side.
        if ( GetFirstInPersistentObject(oOtherSide) == OBJECT_INVALID )
        {
            // Ambushed!
            FloatingTextStringOnCreature("You have been ambushed!", oPC, FALSE);
            // Determine the ambushers.
            int nNumEnemies;
            string sCreature;
            switch ( d4() )
            {
                case 1: nNumEnemies = 6; sCreature = "gt_gnollwarrior"; break;
                case 2: nNumEnemies = 6; sCreature = "gt_bugbear";      break;
                case 3: nNumEnemies = 4; sCreature = "gt_ogremage";     break;
                case 4: nNumEnemies = 3; sCreature = "gt_gargoyle";     break;
            }
            // Spawn the ambushers.
            while ( nNumEnemies-- > 0 )
                CreateObject(OBJECT_TYPE_CREATURE, sCreature, lSpawnPoint);
        }
    }//else (passed strength check)
}


// Does the jump to the other side.
// Assign this to whoever is to jump.
void JumpThroughCurtain(object oTarget, vector vFacingPoint)
{
    // Teleport to the other side.
    ClearAllActions();
    ActionJumpToObject(oTarget);
    ActionDoCommand(SetFacingPoint(vFacingPoint));

    // Special dex check to see if we stay on our feet.
    int nFallChance = 50; // percent
    int nDex = GetAbilityScore(OBJECT_SELF, ABILITY_DEXTERITY);
    if ( nDex < 9 )
        nFallChance += (9 - nDex) * 5;  // Increases the chance of falling.
    else if ( nDex > 12 )
        nFallChance += (12 - nDex) * 5; // Decreases the chance of falling.
    if ( d100() <= nFallChance )
    {
        // Failed the check; PC falls down & is dazed.
        // (Inside a commandable check because we will mess with commandability.)
        if ( GetCommandable() )
        {
            ActionPlayAnimation(ANIMATION_LOOPING_DEAD_FRONT, 1.0, 3.0);
            ActionDoCommand(SetCommandable(TRUE));
            SetCommandable(FALSE);
            DelayCommand(3.2, ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectDazed(), OBJECT_SELF, 5.0));
        }
        else
            // Probably should not get here, but needs to be implemented, just in case.
            // Extend the daze to cover what would have been the simulated knockdown.
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectDazed(), OBJECT_SELF, 9.0);
    }
}

