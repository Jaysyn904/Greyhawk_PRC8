//::///////////////////////////////////////////////
//:: FileName undead52
//:://////////////////////////////////////////////

void main()
{
    // Set the variables
    object book;
    object oPC;
    book = GetItemPossessedBy(GetPCSpeaker(),"libramofnecroman");
    SetLocalString(book, "undead5", "wogsumspectre001");
}
