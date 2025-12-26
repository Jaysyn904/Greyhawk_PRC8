// Actions Taken when a PC fails Volte's door's fear check.

#include "x3_inc_horse"

void main()
{
    object oSelf = OBJECT_SELF;
    object oPC = GetPCSpeaker();
    effect eFearVFX = EffectVisualEffect(VFX_DUR_MIND_AFFECTING_FEAR);

    // Run away!
    SetActionMode(oPC, ACTION_MODE_DETECT, FALSE);
    SetActionMode(oPC, ACTION_MODE_STEALTH, FALSE);
    AssignCommand(oPC, ClearAllActions());
    AssignCommand(oPC, ActionMoveAwayFromObject(oSelf, TRUE));

    if ( HorseGetIsMounted(oPC) )
    {
        // The horse, not the PC is running away. No real fear effect.
        ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eFearVFX, oPC, 12.0);
        // But we still must flee for a bit.
        AssignCommand(oPC, SetCommandable(FALSE, oPC));
        DelayCommand(10.0, SetCommandable(TRUE, oPC)); // Slightly earlier than the VFX expires. Just because. :)
    }
    else if ( !GetIsImmune(oPC, IMMUNITY_TYPE_FEAR) )
    {
        // Be afraid. Be very, very afraid.
        SetLocalObject(oPC, "FEAR_SOURCE", oSelf);
        effect eFear = SupernaturalEffect(EffectLinkEffects(eFearVFX, EffectFrightened()));
        ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eFear, oPC, 60.0);

        // Mark this PC as permanently failing the save.
        SetLocalInt(OBJECT_SELF, "FearSaveFailed_" + ObjectToString(oPC), TRUE);
    }
}

