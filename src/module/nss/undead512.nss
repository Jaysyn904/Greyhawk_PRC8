//::///////////////////////////////////////////////
//:: FileName undead5 12
//:://////////////////////////////////////////////

void main()
{
    // Set the variables
    object book;
    object oPC;
    book = GetItemPossessedBy(GetPCSpeaker(),"libramofnecroman");
    SetLocalString(book, "undead5", "wogsumdemilich02");
}
