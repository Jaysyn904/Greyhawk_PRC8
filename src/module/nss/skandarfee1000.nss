//::///////////////////////////////////////////////
//:: FileName skandarfee1000
//:://////////////////////////////////////////////
//:://////////////////////////////////////////////
//:: Created By: Script Wizard
//:: Created On: 12/16/04 2:38:10 PM
//:://////////////////////////////////////////////
void main()
{
    object oItemToTake = GetItemPossessedBy(GetPCSpeaker(), "NotetoImogen");
    DestroyObject(oItemToTake);
    // Remove some gold from the player
    TakeGoldFromCreature(1000, GetPCSpeaker(), FALSE);
}
