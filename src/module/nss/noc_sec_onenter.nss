//:://////////////////////////////////////////////////
//:: X0_O2_SEC_DOOR2
//::    This is an OnEntered script for a generic trigger.
//::    When a PC enters the trigger area, it will perform
//::    a check to determine if the secret item is revealed,
//::    then make it appear if so.
//::
//::    Secret item to be revealed: Secret Stone Door
//::    Checking for: SKILL_SEARCH
//::
//:: Copyright (c) 2002 Floodgate Entertainment
//:: Created By: Naomi Novik
//:: Created On: 12/08/2002
//:://////////////////////////////////////////////////

// customised by DM Nocturne for WoG
#include "x0_i0_secret"


void main()
{
    object trig = OBJECT_SELF;
    object oEntered = GetEnteringObject();

    // noc: do not allow finding secret doors during combat
    if ( GetIsInCombat(oEntered) )
        return;

    if (GetIsSecretItemRevealed())
        return;

    // noc: name of a local var on an item whose value must be 1 to reveal
    string tag = GetLocalString(trig, "QuestItem");
    string var = GetLocalString(trig, "QuestVariable");
    if ( GetStringLength(tag) > 0 && GetStringLength(var) > 0 )
    {
        object item = GetItemPossessedBy(oEntered, tag);
        if ( !GetIsObjectValid(item) )
        {
            PrintString("[noc_sec_onenter] not found: " + tag + " - DONE");
            return; // denied
        }
        int val = GetLocalInt(item, var);
        if (val != 1)
        {
            PrintString("[noc_sec_onenter] " + var + " == " + IntToString(val) + " - DONE");
            return; // denied
        }
    }

    // OK: try to detect the secret
    if ( DetectSecretItem(oEntered)) {
        if (!GetIsPC(oEntered)) {
            // If a henchman, alert the PC if we make the detect check
            object oMaster = GetMaster(oEntered);
            if (GetIsObjectValid(oMaster)
                && oEntered == GetAssociate(ASSOCIATE_TYPE_HENCHMAN, oMaster))
            {
                AssignCommand(oEntered, PlayVoiceChat(VOICE_CHAT_SEARCH));
            }
        } else {
            // It's a PC, reveal the item
            AssignCommand(oEntered, PlayVoiceChat(VOICE_CHAT_LOOKHERE));
            RevealSecretItem("x0_sec_door2");
        }
    }
}
