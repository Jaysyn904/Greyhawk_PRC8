//::///////////////////////////////////////////////
//:: FileName freddieflodin
//:://////////////////////////////////////////////
//:://////////////////////////////////////////////
//:: Created By: Script Wizard
//:: Created On: 5/25/2007 11:26:41 PM
//:://////////////////////////////////////////////
void main()
{
    // Give the speaker some XP
    GiveXPToCreature(GetPCSpeaker(), 3);

    // Give the speaker the items
    CreateItemOnObject("lortmillager", GetPCSpeaker(), 1);


    // Remove some gold from the player
    TakeGoldFromCreature(2500, GetPCSpeaker(), TRUE);
}
