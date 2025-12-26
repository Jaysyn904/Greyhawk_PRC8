// Removes all items from shipwrecked players.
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
    object oTarget;
    effect eEffect;
    effect eVFX;
    effect eDamage;
    object oSelf = OBJECT_SELF;

    // Get the creature who triggered this event.
    object oPC = GetEnteringObject();

    // Only fire for (real) PCs.
    if ( !GetIsPC(oPC)  ||  GetIsDMPossessed(oPC) )
        return;

        // Only fire once per PC.
    if ( GetLocalInt(oPC, "DO_ONCE__" + GetTag(OBJECT_SELF)) )
        return;
    SetLocalInt(oPC, "DO_ONCE__" + GetTag(OBJECT_SELF), TRUE);

    // PCs lose a bit of gold, food, and their tinderbox.
    TakeGoldFromCreature(250, oPC, TRUE);
    RemoveAllItems(oPC, "FoodRICH");
    RemoveAllItems(oPC, "HC_Tinderbox");
    RemoveAllItems(oPC, "FoodRation");

    // Cause damage.
    eDamage = EffectDamage(d4(3), DAMAGE_TYPE_MAGICAL);
    eVFX = EffectVisualEffect(134);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eDamage, oPC);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX   , oPC);

    // Apply an effect.
    eEffect = SupernaturalEffect(EffectKnockdown());
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eEffect, oPC, 20.0);

    // Make changes to the sound object "ShipwreckSounds.
    oTarget = GetObjectByTag("ShipwreckSounds");
    SoundObjectPlay(oTarget);

    // Send a message to the player's chat window.
    DelayCommand(10.0, SendMessageToPC(oPC, "You awake, as if from a dark dream, cold, wet and alone, upon a strange shore. Your tinder is ruined.  Your rations swept away."));
}

