//::///////////////////////////////////////////////
//:: FileName summons61
//:://////////////////////////////////////////////

void main()
{
    // Set the variables
    object book;
    object oPC;
    book = GetItemPossessedBy(GetPCSpeaker(),"bookofsummons");
    SetLocalString(book, "summons6", "WoG_DIRETIGER001");
}

