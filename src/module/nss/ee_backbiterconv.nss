void main()
{

object oPC = GetPCSpeaker();

    // Give "biter" to the PC.
    CreateItemOnObject("wog_backbiter", oPC);

    // Take "Backbiter" from "statue".
    object oStatue = GetObjectByTag("EE_FireGiantStatue");
    oStatue = GetObjectByTag("WoG_Backbiter");
    DestroyObject(GetItemPossessedBy(oStatue, "WoG_Backbiter"));

    SetPlotFlag(oStatue, FALSE);
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_DUST_EXPLOSION), GetLocation(oStatue));
    DestroyObject(oStatue, 0.4);
}

