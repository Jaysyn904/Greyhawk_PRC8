
// Put this under "Actions Taken" in the conversation editor.


#include "x0_i0_partywide"


// Removes all items (with the specified tag, if provided) from oCreature.
void RemoveAllItems(object oCreature, string sTag="");
void RemoveAllItems(object oCreature, string sTag="")
{
    object oItem = GetFirstItemInInventory(oCreature);
    while ( oItem != OBJECT_INVALID )
    {
        if ( "" == sTag  ||  GetTag(oItem) == sTag )
            DestroyObject(oItem);
        oItem = GetNextItemInInventory(oCreature);
    }
}


void main()
{
    // Get the PC who is in this conversation.
    object oPC = GetPCSpeaker();

    // Have the PC perform a sequence of actions.
    AssignCommand(oPC, ClearAllActions());
    AssignCommand(oPC, ActionDoCommand(SetFacingPoint(GetPosition(GetNearestObjectByTag("dmw_fionduntaro")))));
    AssignCommand(oPC, ActionWait(1.0));
    AssignCommand(oPC, ActionPlayAnimation(ANIMATION_LOOPING_GET_MID, 1.0, 3.0));
    AssignCommand(oPC, ActionWait(1.0));
    AssignCommand(oPC, ActionPlayAnimation(ANIMATION_LOOPING_GET_LOW, 1.0, 3.0));
    AssignCommand(oPC, ActionWait(1.0));
    AssignCommand(oPC, ActionTakeItem(GetItemPossessedBy(OBJECT_SELF, "DMW_DragonEggItem"), oPC));

    // Take "DMW_DragonEgg" from the PC.
    DelayCommand(6.0, RemoveAllItems(oPC, "DMW_DragonEggItem"));

    // Give 800 experience (to party) to the PC.
    GiveXPToAll(oPC, 800);
}

