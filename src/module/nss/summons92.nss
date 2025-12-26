//::///////////////////////////////////////////////
//:: FileName summons92
//:://////////////////////////////////////////////

void main()
{
    // Set the variables
    object book;
    object oPC;
    book = GetItemPossessedBy(GetPCSpeaker(),"bookofsummons");
    SetLocalString(book, "summons9", "WoG_S_EARTHELD");
}

