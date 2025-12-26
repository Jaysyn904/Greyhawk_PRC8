//::///////////////////////////////////////////////
//:: FileName quillgiving
//:://////////////////////////////////////////////
//:://////////////////////////////////////////////
//:: Created By: Script Wizard
//:: Created On: 5/28/2007 11:29:12 PM
//:://////////////////////////////////////////////
void main()
{
    // Give the speaker the items
    CreateItemOnObject("tk_itemnamer", GetPCSpeaker(), 1);


    // Remove some gold from the player
    TakeGoldFromCreature(5000, GetPCSpeaker(), FALSE);
}
