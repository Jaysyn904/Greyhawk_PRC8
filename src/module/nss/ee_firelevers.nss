//Dm Wise 7-19-10
//This is OnUsed script for Gongs in ToEE Fire Temple
//Activating Gongs disables the trap.  I'm 100% certain there
//is a more elegant way of doing this, but I'm going with KISS principle

void main()
{

    object oPC = GetLastUsedBy();
    if (!GetIsPC(oPC))
        return;
    //A bit of sound
    object oSoundFx;
    oSoundFx = GetObjectByTag("EE_GongRings");
    SoundObjectPlay(oSoundFx);

    //DisableTrap with a brief explosion signifying that something happened
    object oFireTrap;
    oFireTrap = GetNearestObjectByTag("EE_FireTempTrap");
    int nInt;
    nInt = GetObjectType(oFireTrap);
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_GAS_EXPLOSION_FIRE), GetLocation(oFireTrap));
    DestroyObject(oFireTrap, 0.3);

}
