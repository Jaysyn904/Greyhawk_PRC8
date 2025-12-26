//::///////////////////////////////////////////////
//:: FileName undead32
//:://////////////////////////////////////////////

void main()
{
    // Set the variables
    object book;
    object oPC;
    book = GetItemPossessedBy(GetPCSpeaker(),"libramofnecroman");
    SetLocalString(book, "undead3", "wogsumdoomkght01");
}
