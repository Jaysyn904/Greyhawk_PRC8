//::///////////////////////////////////////////////
//:: FileName summons75
//:://////////////////////////////////////////////

void main()
{
    // Set the variables
    object book;
    object oPC;
    book = GetItemPossessedBy(GetPCSpeaker(),"bookofsummons");
    SetLocalString(book, "summons7", "WoG_BATTDEVOUR");
}

