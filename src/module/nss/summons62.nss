//::///////////////////////////////////////////////
//:: FileName summons62
//:://////////////////////////////////////////////

void main()
{
    // Set the variables
    object book;
    object oPC;
    book = GetItemPossessedBy(GetPCSpeaker(),"bookofsummons");
    SetLocalString(book, "summons6", "wog_grayrend001");
}

