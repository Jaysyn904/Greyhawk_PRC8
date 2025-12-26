//::///////////////////////////////////////////////
//:: FileName summons96
//:://////////////////////////////////////////////

void main()
{
    // Set the variables
    object book;
    object oPC;
    book = GetItemPossessedBy(GetPCSpeaker(),"bookofsummons");
    SetLocalString(book, "summons9", "wog_s_mindfvener");
}

