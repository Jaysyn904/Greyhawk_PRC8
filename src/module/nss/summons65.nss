//::///////////////////////////////////////////////
//:: FileName summons65
//:://////////////////////////////////////////////

void main()
{
    // Set the variables
    object book;
    object oPC;
    book = GetItemPossessedBy(GetPCSpeaker(),"bookofsummons");
    SetLocalString(book, "summons6", "wog_sum_blackmam");
}

