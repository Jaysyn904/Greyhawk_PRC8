//::///////////////////////////////////////////////
//:: FileName summons71
//:://////////////////////////////////////////////

void main()
{
    // Set the variables
    object book;
    object oPC;
    book = GetItemPossessedBy(GetPCSpeaker(),"bookofsummons");
    SetLocalString(book, "summons7", "wog_s_airhuge001");
}

