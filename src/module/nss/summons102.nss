//::///////////////////////////////////////////////
//:: FileName summons10 2
//:://////////////////////////////////////////////

void main()
{
    // Set the variables
    object book;
    object oPC;
    book = GetItemPossessedBy(GetPCSpeaker(),"bookofsummons");
    SetLocalString(book, "summons10", "WoG_S_EARTHPRINC");
}

