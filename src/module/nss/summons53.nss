//::///////////////////////////////////////////////
//:: FileName summons53
//:://////////////////////////////////////////////

void main()
{
    // Set the variables
    object book;
    object oPC;
    book = GetItemPossessedBy(GetPCSpeaker(),"bookofsummons");
    SetLocalString(book, "summons5", "wog_willowisp001");
}

