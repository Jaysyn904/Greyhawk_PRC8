
// Removes all items (with the specified tag, if provided) from oCreature.
void RemoveAllItems(object oCreature, string sTag="");
void RemoveAllItems(object oCreature, string sTag="")
{
    object oItem = GetFirstItemInInventory(oCreature);
    while ( oItem != OBJECT_INVALID )
    {
        if ( "" == sTag  ||  GetTag(oItem) == sTag )
            DestroyObject(oItem);
        oItem = GetNextItemInInventory(oCreature);
    }
}


void main()
{
    effect eVFX;

    // Get the PC who is in this conversation.
    object oPC = GetPCSpeaker();

    // Take "DMW_CultKey" from the PC.
    RemoveAllItems(oPC, "DMW_CultKey");

    // Apply a visual effect.
    eVFX = EffectVisualEffect(VFX_IMP_DUST_EXPLOSION);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oPC);

    // Have text appear over the PC's head.
    DelayCommand(2.0, FloatingTextStringOnCreature("Foul sorcery!  The key in your hand crumbles to rust!", oPC));
}

