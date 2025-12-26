void main()
{

    object oPC = GetPCSpeaker();
    CreateItemOnObject("ee_posioncloak", oPC);
    object oTarget;
    oTarget = GetObjectByTag("EE_MedusaStatue");
    int nInt;
    nInt = GetObjectType(oTarget);
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_DUST_EXPLOSION), GetLocation(oTarget));
    DestroyObject(oTarget, 0.3);

}
