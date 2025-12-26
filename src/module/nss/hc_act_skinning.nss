//::///////////////////////////////////////////////
//:: Skinning knife
//:: hc_act_skinning
//:://////////////////////////////////////////////
/*
    Skins target animal for player.
    Rewrite of the HCR script because it was annoying. -- Krit
*/

#include "hc_inc_npccorpse"
#include "hc_text_activate"


// Blueprint of raw meat.
const string HC_RES_SKINNING_MEAT   = "it_mmidmisc006";


// Wrapper for the skinning actions so they can be placed in the action queue.
//
void SkinIt(object oCorpse, object oBody)
{
    // Make sure the animal wasn't raised while we waited for the action queue.
    if( !GetIsDead(oBody) )
        SendMessageToPC(OBJECT_SELF, NOTDEAD);
    else
    {
        // Feedback.
        FloatingTextStringOnCreature("*" + GetName(OBJECT_SELF) + SKINNING, OBJECT_SELF);
        // Add some raw meat to our inventory.
        CreateItemOnObject(HC_RES_SKINNING_MEAT);
        // Remove the corpse and visible body.
        HC_NPCCorpse_CleanUp(oCorpse, TRUE);
    }
}

// Main function.
//
void main()
{
    // Handle HCR virtual paramters.
    object oCorpse = GetLocalObject(OBJECT_SELF, "OTHER");
    DeleteLocalObject(OBJECT_SELF, "OTHER");
    DeleteLocalObject(OBJECT_SELF, "ITEM");

    // Find the creature associated with the corpse.
    object oBody = GetLocalObject(oCorpse, HC_VAR_NPCCORPSE_BODY);

    // Make sure the target is a corpse.
    if ( !GetIsObjectValid(oCorpse) || !GetIsObjectValid(oBody) )
    {
        SendMessageToPC(OBJECT_SELF, "That does not seem to be a valid corpse.");
        return;
    }

    // Make sure the corpse is a type that can be skinned.
    if( GetRacialType(oBody) != RACIAL_TYPE_ANIMAL )
    {
        SendMessageToPC(OBJECT_SELF, ANIMALONLY);
        return;
    }

    // Queue up the skinning actions.
    ActionMoveToObject(oBody, TRUE, 0.5);
    ActionPlayAnimation(ANIMATION_LOOPING_GET_LOW, 1.0, 1.0);
    ActionDoCommand(SkinIt(oCorpse, oBody));
}
