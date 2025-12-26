// On enter script for the trigger in the Victorious Return to Urnst.


void main()
{
    object oPC = GetEnteringObject();

    // Only fire for PCs.
    if ( !GetIsPC(oPC) )
        return;

    // Only fire once.
    if ( GetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF)) )
        return;
    SetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF), TRUE);

    // Visual effect.
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectVisualEffect(VFX_DUR_PROTECTION_ELEMENTS), oPC, 2.0);
    // Start convo with Seer.
    AssignCommand(oPC, ClearAllActions());
    AssignCommand(oPC, ActionStartConversation(GetObjectByTag("GT_Seer_End")));
}

