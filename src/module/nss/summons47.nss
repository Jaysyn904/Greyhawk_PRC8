//::///////////////////////////////////////////////
//:: FileName summons47
//:://////////////////////////////////////////////

void main()
{
    // Set the variables
    object book;
    object oPC;
    book = GetItemPossessedBy(GetPCSpeaker(),"bookofsummons");
    SetLocalString(book, "summons4", "wog_beetlesli001");
}

