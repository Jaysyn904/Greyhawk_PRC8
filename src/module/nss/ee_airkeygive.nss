void main()
{
    object oPC = GetPCSpeaker();

    // Visual effect near the PC speaker.
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT,
                          EffectVisualEffect(VFX_IMP_PULSE_WIND),
                          GetLocation(oPC));

    // Visual effect near the NPC speaker.
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT,
                          EffectVisualEffect(VFX_IMP_PULSE_WIND),
                          GetLocation(OBJECT_SELF));

    // Plus more sound effects.
    SoundObjectPlay(GetObjectByTag("EE_AirGush"));

    // Remove an item.
    DestroyObject(GetItemPossessedBy(oPC, "EE_WaterSacrifice"));

    // Add an item.
    CreateItemOnObject("ee_airkey", oPC);
}
