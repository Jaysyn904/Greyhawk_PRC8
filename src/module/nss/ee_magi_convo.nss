void main()
{
    object oPC = GetPCSpeaker();

    // Give "biter" to the PC.
    CreateItemOnObject("ee_iceamulet", oPC);;

     object oStatue = GetObjectByTag("EE_MagiStatue");
    SetPlotFlag(oStatue, FALSE);

    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_DUST_EXPLOSION), GetLocation(oStatue));
    DestroyObject(oStatue, 0.4);
}

