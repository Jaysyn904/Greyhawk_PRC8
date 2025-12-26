//::///////////////////////////////////////////////
//:: FileName summons86
//:://////////////////////////////////////////////

void main()
{
    // Set the variables
    object book;
    object oPC;
    book = GetItemPossessedBy(GetPCSpeaker(),"bookofsummons");
    SetLocalString(book, "summons8", "wog_s_elemiceg");
}

