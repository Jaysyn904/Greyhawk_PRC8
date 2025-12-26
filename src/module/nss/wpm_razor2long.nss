
void RestoreBlackrazor(object pc, object br)
{
    br = GetItemPossessedBy(pc, "wpm_blackrazor");
    if ( GetIsObjectValid(br) )
    {
        SendMessageToPC(pc, "BUG: Failed to remove Blackrazor (bastard sword).");
        return;
    }

    // create new version
    br = CreateItemOnObject("wpm_longrazor", pc);
    if ( GetIsObjectValid(br) )
    {
        SetIdentified(br, TRUE);
        AssignCommand(pc, ActionEquipItem(br, INVENTORY_SLOT_RIGHTHAND));
    }
    else
        SendMessageToPC(pc, "BUG: Failed to create Blackrazor (longsword).");
}

void main()
{
    object pc = GetPCSpeaker();
    object br = GetItemPossessedBy(pc, "wpm_blackrazor");
    if ( !GetIsObjectValid(br) )
    {
        SendMessageToPC(pc, "You are no longer in possession of Blackrazor");
        return;
    }

    effect eVis = EffectVisualEffect(VFX_IMP_DEATH_WARD);
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eVis, pc, 2.0f);
    AssignCommand(GetModule(), DestroyObject(br, 0.5f));
    AssignCommand(GetModule(), DelayCommand(1.5f, RestoreBlackrazor(pc, br)));
}

