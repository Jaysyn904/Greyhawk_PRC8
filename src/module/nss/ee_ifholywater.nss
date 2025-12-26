int StartingConditional()
{
    object oPC = GetPCSpeaker();

    // Check for holy water (BioWare, CEP, or HCR).
    return  GetItemPossessedBy(oPC, "X1_WMGRENADE005") != OBJECT_INVALID  ||
            GetItemPossessedBy(oPC, "zep_holy_water")  != OBJECT_INVALID  ||
            GetItemPossessedBy(oPC, "hc_holywater")  != OBJECT_INVALID;
}

