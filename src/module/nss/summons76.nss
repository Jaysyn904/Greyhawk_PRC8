//::///////////////////////////////////////////////
//:: FileName summons76
//:://////////////////////////////////////////////

void main()
{
    // Set the variables
    object book;
    object oPC;
    book = GetItemPossessedBy(GetPCSpeaker(),"bookofsummons");
    SetLocalString(book, "summons7", "wog_beardireaged");
}

