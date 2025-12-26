//::///////////////////////////////////////////////
//:: FileName summons57
//:://////////////////////////////////////////////

void main()
{
    // Set the variables
    object book;
    object oPC;
    book = GetItemPossessedBy(GetPCSpeaker(),"bookofsummons");
    SetLocalString(book, "summons5", "wog_beetlesta001");
}

