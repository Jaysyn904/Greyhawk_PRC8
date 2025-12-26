//::///////////////////////////////////////////////
//:: FileName summons56
//:://////////////////////////////////////////////

void main()
{
    // Set the variables
    object book;
    object oPC;
    book = GetItemPossessedBy(GetPCSpeaker(),"bookofsummons");
    SetLocalString(book, "summons5", "wog_elemashl001");
}

