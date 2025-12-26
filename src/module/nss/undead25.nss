//::///////////////////////////////////////////////
//:: FileName undead25
//:://////////////////////////////////////////////

void main()
{
    // Set the variables
    object book;
    object oPC;
    book = GetItemPossessedBy(GetPCSpeaker(),"libramofnecroman");
    SetLocalString(book, "undead2", "wogsumdoomkght01");
}
