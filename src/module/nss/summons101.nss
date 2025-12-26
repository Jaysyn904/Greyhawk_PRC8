//::///////////////////////////////////////////////
//:: FileName summons10 1
//:://////////////////////////////////////////////

void main()
{
    // Set the variables
    object book;
    object oPC;
    book = GetItemPossessedBy(GetPCSpeaker(),"bookofsummons");
    SetLocalString(book, "summons10", "wog_s_airelder01");
}

