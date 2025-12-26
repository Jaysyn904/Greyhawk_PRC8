#include "wog_horse_inc"

void main()
{
    object pc = GetPCSpeaker();
    object horse = GetCraftingHorse(pc);
    DeleteLocalObject(pc, "WOG_HORSE_TMP");
    if ( !GetIsObjectValid(horse) )
    {
        SendMessageToPC(pc, "Lost track of horse while preparing to save - please report bug");
        return;
    }
    object whistle = InitWhistle(pc);

    // store enough info on whistle to restore the horse
    SetLocalString(whistle, "SAVED_RESREF", GetResRef(horse));
    SetLocalString(whistle, "SAVED_NAME", GetName(horse));
    SetLocalInt(whistle, "SAVED_APPEARANCE", GetAppearanceType(horse));

    // store save location on the module so it will be here only until
    // next server reset
    string locKey = GetName(pc) + GetPCPlayerName(pc) + "LOC";
    SetLocalLocation(GetModule(), locKey, GetLocation(horse));

    effect unsummon = EffectVisualEffect(VFX_IMP_UNSUMMON);
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, unsummon, horse, 3.0f);
    DestroyObject(horse, 0.5f);
}
