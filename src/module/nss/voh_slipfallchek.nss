void main()
{
    effect eEffect;
    int nHench;
    object oHench;
    object oTarget;

    // Get the creature who triggered this event.
    object oPC = GetEnteringObject();

    // Only fire for (real) PCs.
    if ( !GetIsPC(oPC)  ||  GetIsDMPossessed(oPC) )
        return;

    // Only fire once per PC.
    if ( GetLocalInt(oPC, "DO_ONCE__" + GetTag(OBJECT_SELF)) )
        return;
    SetLocalInt(oPC, "DO_ONCE__" + GetTag(OBJECT_SELF), TRUE);

    // If a skill check (tumble) is successful.
    if ( GetHasSkill(SKILL_TUMBLE, oPC)  &&  GetIsSkillSuccessful(oPC, SKILL_TUMBLE, 12) )
    {
        // Find the location to which to teleport.
        oTarget = GetWaypointByTag("VoHTest");

        // Save the PC's current location for the return trip.
        SetLocalLocation(oPC, "ls_stored_loc", GetLocation(oPC));

        // Teleport the PC.
        AssignCommand(oPC, ClearAllActions());
        AssignCommand(oPC, JumpToObject(oTarget));

        // Also teleport associates.
        oHench = GetAssociate(ASSOCIATE_TYPE_ANIMALCOMPANION, oPC);
        AssignCommand(oHench, ClearAllActions());
        AssignCommand(oHench, JumpToObject(oTarget));
        oHench = GetAssociate(ASSOCIATE_TYPE_DOMINATED, oPC);
        AssignCommand(oHench, ClearAllActions());
        AssignCommand(oHench, JumpToObject(oTarget));
        oHench = GetAssociate(ASSOCIATE_TYPE_FAMILIAR, oPC);
        AssignCommand(oHench, ClearAllActions());
        AssignCommand(oHench, JumpToObject(oTarget));
        oHench = GetAssociate(ASSOCIATE_TYPE_SUMMONED, oPC);
        AssignCommand(oHench, ClearAllActions());
        AssignCommand(oHench, JumpToObject(oTarget));

        // Support for multiple henchmen (includes horses).
        nHench = 1;
        oHench = GetHenchman(oPC, 1);
        while ( oHench != OBJECT_INVALID )
        {
            AssignCommand(oHench, ClearAllActions());
            AssignCommand(oHench, JumpToObject(oTarget));
            // Next henchman.
            oHench = GetHenchman(oPC, ++nHench);
        }

        // Send a message to the player's chat window.
        SendMessageToPC(oPC, "It was slippery but you made it without falling in.");
    }
    else
    {
        // Apply an effect.
        eEffect = SupernaturalEffect(EffectKnockdown());
        ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eEffect, oPC, 6.0);

        // Send a message to the player's chat window.
        SendMessageToPC(oPC, "Your boots slip on the slime and mold covering the old drawbridge remains!");
    }
}

