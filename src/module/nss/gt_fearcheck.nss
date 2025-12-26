// "Text Appears When" script -- DC 22 will save vs. fear.

int StartingConditional()
{
    object oPC = GetPCSpeaker();

    return GetIsImmune(oPC, IMMUNITY_TYPE_FEAR)  ||
           WillSave(oPC, 22, SAVING_THROW_TYPE_FEAR);
}
