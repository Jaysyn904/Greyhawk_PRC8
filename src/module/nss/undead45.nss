//::///////////////////////////////////////////////
//:: FileName undead45
//:://////////////////////////////////////////////

void main()
{
    // Set the variables
    object book;
    object oPC;
    book = GetItemPossessedBy(GetPCSpeaker(),"libramofnecroman");
    SetLocalString(book, "undead4", "wogsumwraith001");
}
