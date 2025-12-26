// OnUsed event handler for the Soul Gem placeable.
// Restores the trapped souls of PCs and gives the user the Gem.

void main()
{
    object oGem = OBJECT_SELF;
    object oArea = GetArea(oGem);
    object oUser = GetLastUsedBy();
    object oTarget, oVictim;    // Used in a loop.
    location lVictim;           // Used in a loop.
    location lGem = GetLocation(oGem);

    // Force field must be destroyed first.
    if ( !GetLocalInt(oGem, "ForceFieldDestroyed") )
        return;

    // Familiars are not permitted to use this placeable.
    if ( GetIsPossessedFamiliar(oUser) )
    {
        FloatingTextStringOnCreature(GetName(oUser) + " is not able to touch the Soul Gem.", oUser, FALSE);
        return;
    }

    // Safety measure -- only fire once.
    if ( GetLocalInt(oGem, GetTag(oGem)) )
        return;
    SetLocalInt(oGem, GetTag(oGem), TRUE);

    // Give rewards.
    CreateItemOnObject("itemsoulgem", oUser);
    GiveXPToCreature(oUser, 500);

    // The placeable is no more.
    SoundObjectPlay(GetNearestObjectByTag("SoulGemVictory"));
    DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                        EffectVisualEffect(VFX_DUR_CUTSCENE_INVISIBILITY), oGem));
    DestroyObject(oGem, 30.0);  // Make sure all necessary "spells" get cast.
    SetLocalInt(oArea, "SoulGem_Captured", TRUE);

    // Release the trapped souls of PCs.
    int nVictimCount = GetLocalInt(oArea, "SoulGem_Victim_Count");
    string sVictimCount;
    // Loop through victims.
    while ( nVictimCount-- > 0 )
    {
        sVictimCount = IntToString(nVictimCount);
        oVictim = GetLocalObject(oArea, "SoulGem_Victim_" + sVictimCount);

        // Use a fake target for the visual effect to prevent possible undesired
        // side-effects (and because a fake spell might not fire reliably) and
        // in case oVictim has logged out.
        lVictim = GetLocalLocation(oArea, "SoulGem_Victim_Location_" + sVictimCount);
        oTarget = CreateObject(OBJECT_TYPE_PLACEABLE, "x0_plc_bomb", lVictim);

        // Visually restore the victim's soul.
        ActionCastSpellAtObject(SPELL_PHANTASMAL_KILLER, oTarget, METAMAGIC_ANY,
                                TRUE, 0, PROJECTILE_PATH_TYPE_DEFAULT, TRUE);

        if ( GetIsObjectValid(oVictim) )
        {
            // Raise the victim.
            DeleteLocalInt(oVictim, "SoulGem_Victim");
            DelayCommand(0.5, ActionCastSpellAtObject(SPELL_RAISE_DEAD, oVictim, METAMAGIC_ANY,
                                TRUE, 0, PROJECTILE_PATH_TYPE_DEFAULT, TRUE));
        }
        // else oVictim logged out, and the other scripts will compensate.

        // Cleanup.
        DestroyObject(oTarget, 12.0);
    }
}

