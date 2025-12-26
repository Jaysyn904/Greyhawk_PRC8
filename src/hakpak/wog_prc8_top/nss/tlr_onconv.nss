//::///////////////////////////////////////////////
//:: Tailoring - on Conversation
//:: tlr_onconv.nss
//:: Copyright (c) 2003 Jake E. Fitch
//:://////////////////////////////////////////////
/*

*/
//:://////////////////////////////////////////////
//:: Created By: Jake E. Fitch (Milambus Mandragon)
//:: Created On:March 9, 2004
//:: Modified By: The Krit
//:://////////////////////////////////////////////

#include "nw_i0_generic"
#include "tlr_include"


// Checks to see if the given appearance is a part-based appearance.
int IsPartBased(int iAppearance)
{
    return "P" == Get2DAString("appearance", "MODELTYPE", iAppearance);
}


// Makes the caller's outfit look like the source creature's.
void CopyOutfit(object oCopyFrom);
void CopyOutfit(object oCopyFrom)
{
    object oFromItem = GetItemInSlot(INVENTORY_SLOT_CHEST, oCopyFrom);
    object oToItem = GetItemInSlot(INVENTORY_SLOT_CHEST);

    // There is an assumption that the NPC is always wearing something, even
    // if all parts of the outfit are removed. If the PC is not wearing
    // something, then we'll copy a bunch of invalid parts, resulting in an
    // outfit with all parts removed. So no need to validate either item.
    CopyItemAppearanceComplex(oFromItem, oToItem, OBJECT_SELF, INVENTORY_SLOT_CHEST);
}

// Makes the caller's cloak or helmet look like the source creature's.
void CopyHybrid(object oCopyFrom, int iSlot);
void CopyHybrid(object oCopyFrom, int iSlot)
{
    object oFromItem = GetItemInSlot(iSlot, oCopyFrom);
    object oToItem = GetItemInSlot(iSlot);

    if ( oFromItem == OBJECT_INVALID )
        // Cloaks and helmets will be re-used from inventory, so just unequip.
        ActionUnequipItem(oToItem);
    else {
        // Make sure we have a target item.
        if ( oToItem == OBJECT_INVALID )
            oToItem = (iSlot == INVENTORY_SLOT_HEAD) ? GetTailorHelmet()
                                                     : GetTailorCloak();
    }
}

// Makes the caller's visible gear look like the source creature's.
void CopyVisibleGear(object oCopyFrom);
void CopyVisibleGear(object oCopyFrom)
{
    // Copy gear.
    CopyOutfit(oCopyFrom);
    CopyHybrid(oCopyFrom, INVENTORY_SLOT_CLOAK);
    CopyHybrid(oCopyFrom, INVENTORY_SLOT_HEAD);
    // The handheld items are simply destroyed.
    DestroyObject(GetItemInSlot(INVENTORY_SLOT_RIGHTHAND));
    DestroyObject(GetItemInSlot(INVENTORY_SLOT_LEFTHAND));
}

// Gives the caller the appearance type of the parameter.
// Also copies the head, but leaves the other parts for later.
// Returns TRUE if the appearance type actually changed.
int CopyCreatureAppearance(object oCopyFrom);
int CopyCreatureAppearance(object oCopyFrom)
{
    object oSelf = OBJECT_SELF;
    int bAppearanceChanged = FALSE;

    int iNewAppearance = GetAppearanceType(oCopyFrom);
    if ( iNewAppearance < 0 )
        return FALSE; // Something went wrong.

    // Weird, but there's a graphical bug if we try use the following condition
    // (skip setting the appearance type when we'd set it to its current value).
    //if ( GetAppearanceType(oSelf) != iNewAppearance )
        if ( IsPartBased(iNewAppearance) ) {
            SetCreatureAppearanceType(oSelf, iNewAppearance);
            bAppearanceChanged = TRUE;
        }

    // Heads are gender-specific
    if ( GetGender(oSelf) == GetGender(oCopyFrom) )
        SetCreatureBodyPart(CREATURE_PART_HEAD,
                            GetCreatureBodyPart(CREATURE_PART_HEAD, oCopyFrom),
                            oSelf);

    return bAppearanceChanged;
}

// Gives the caller the same body parts as the parameter.
void CopyCreatureParts(object oCopyFrom);
void CopyCreatureParts(object oCopyFrom)
{
    object oSelf = OBJECT_SELF;

    // We are just going to assume we're copying from a part-based appearance.
    // Exceptions should be rare, so an early check would be bad for performance.
    int iPart = -1;
    while ( ++iPart < CREATURE_PART_HEAD ) {
        int iModel = GetCreatureBodyPart(iPart, oCopyFrom);
        if ( iModel >= 0 )
            SetCreatureBodyPart(iPart, iModel, oSelf);
    }
    // For some reason the head disappears after the above. There are times when
    // the head should not be changed, so "copy" it from oSelf to oSelf.
    SetCreatureBodyPart(CREATURE_PART_HEAD,
                        GetCreatureBodyPart(CREATURE_PART_HEAD, oSelf),
                        oSelf);
}

// Gives the caller the creature colors of the parameter.
void CopyCreatureColors(object oCopyFrom);
void CopyCreatureColors(object oCopyFrom)
{
    object oSelf = OBJECT_SELF;

    int iChannel = -1;
    while ( ++iChannel <= COLOR_CHANNEL_TATTOO_2 ) {
        int iColor = GetColor(oCopyFrom, iChannel);
        if ( iColor >= 0 )
            SetColor(oSelf, iChannel, iColor);
    }
}

// Makes the caller look like the provided creature, subject to some conditions.
// Returns TRUE if a delay is needed to let new models load.
int CopyCreature(object oCopyFrom);
int CopyCreature(object oCopyFrom)
{
    object oSelf = OBJECT_SELF;
    float fDelay = 0.0;

    // If the most recent customer is returning, don't reset as they might
    // have accidentally closed the conversation.
    if ( oCopyFrom == GetLocalObject(oSelf, LV_CUSTOMER) )
        return FALSE;
    SetLocalObject(oSelf, LV_CUSTOMER, oCopyFrom);

    // Do the copy.
    CopyCreatureColors(oCopyFrom);
    if ( CopyCreatureAppearance(oCopyFrom) )
        fDelay += 0.6;
    // Cannot copy the parts until the models for the new appearance are loaded.
    DelayCommand(fDelay, CopyCreatureParts(oCopyFrom));
    DelayCommand(fDelay + 0.3, CopyVisibleGear(oCopyFrom));

    return fDelay > 0.0;
}


void main()
{
    // See if what we just 'heard' matches any of our
    // predefined patterns
    int nMatch = GetListenPatternNumber();
    object oShouter = GetLastSpeaker();
    if(!GetIsPC(oShouter))
        return;

    if (nMatch == -1) {
        if (GetCommandable(OBJECT_SELF))
        {
            float fDelay = 0.0;
            ClearAllActions();
            // Some interactions with the speaker, unless they are a DM.
            if ( !GetIsDM(oShouter) ) {
                SetFacingPoint(GetPosition(oShouter));
                if ( CopyCreature(oShouter) )
                    fDelay += 0.3;
                DelayCommand(fDelay, ActionPlayAnimation(ANIMATION_FIREFORGET_BOW));
                fDelay += 0.2;
            }
            // Start the conversation.
            DelayCommand(fDelay, ActionStartConversation(oShouter, "", TRUE));
        }
    } else if (nMatch == 8888) {
        if (GetLocalObject(OBJECT_SELF, "tlr_Client") == oShouter) {
            SetLocalString(OBJECT_SELF, "tlr_Spoken", GetMatchedSubstring(0));
        }
    }
}
