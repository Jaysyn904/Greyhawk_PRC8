//::///////////////////////////////////////////////
//:: FileName summons73
//:://////////////////////////////////////////////

void main()
{
    // Set the variables
    object book;
    object oPC;
    book = GetItemPossessedBy(GetPCSpeaker(),"bookofsummons");
    SetLocalString(book, "summons7", "WoG_S_EARTHHUGE");
}
