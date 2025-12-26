void main()
{
    object oPC = GetModuleItemAcquiredBy();

    // Only fire for PCs.
    if ( !GetIsPC(oPC) )
        return;

    // Possessing this item takes a lot of willpower.
    if ( WillSave(oPC, 30, SAVING_THROW_TYPE_DEATH) )
        AssignCommand(oPC, ActionPlayAnimation(ANIMATION_LOOPING_SPASM, 1.0f, 5.0f));

    else
    {
        object oItem = GetModuleItemAcquired();

        // Failure means death and removal of the item.
        ApplyEffectToObject(DURATION_TYPE_INSTANT, SupernaturalEffect(EffectDeath()), oPC);
        CopyObject(oItem, GetLocation(oPC));
        DestroyObject(oItem);
    }
}

