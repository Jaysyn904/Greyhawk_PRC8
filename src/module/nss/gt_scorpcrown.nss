// Tag-based script for the Scorpion Crown


#include "x2_inc_switches"
#include "tk_utils"
#include "x3_inc_horse"
#include "prc_inc_spells"


// The transformation:
const int    SCORP_APPEARANCE = APPEARANCE_TYPE_STINGER_CHIEFTAIN;
const string SCORP_PORTRAIT   = "po_giascorpa_";

// Local variables stored on the Crown.
const string LV_EQUIP_FLAG  = "EquippedFlag";       // Boolean flag used to recognize re-entries.
const string LV_OWNER       = "CurrentOwner";       // The name of the PC currently possessing this Crown.
const string LV_PLAYER      = "CurrentPlayer";      // The name of the player whose PC currently possesses this Crown.
const string LV_PORTRAIT    = "OriginalPortrait";   // Stores a player's pre-transformation portrait ResRef.

// Local variables stored on the PC.
const string LV_POSSESSES   = "Possesses_";         // Count of Crowns possessed. Followed by the item's tag.


// The individual event handlers.
// They are defined after the main function.

void OnAcquire(object oItem, object oAcquiredBy, object oTakenFrom, int nStackSize);
//void OnActivate(object oItem, object oTarget, location lTarget, object oActivator);
void OnEquip(object oItem, object oEquippedBy);
//void OnHit(object oItem, object oTarget, object oCaster);
//int  OnSpellCast(object oItem, int nSpell, object oCaster);
void OnUnacquire(object oItem, object oLostBy);
void OnUnequip(object oItem, object oUnequippedBy);


// The main function.
void main()
{
    int nEvent = GetUserDefinedItemEventNumber();

    // Spells might continue to their spell scripts. All other events are
    // completely handled by this script.
    if ( nEvent != X2_ITEM_EVENT_SPELLCAST_AT )
        SetExecutedScriptReturnValue();

    // Determine which event triggered this script's execution.
    // Unhandled events are commented out for efficiency.
    switch ( nEvent )
    {
        // Item was acquired.
        case X2_ITEM_EVENT_ACQUIRE:
                OnAcquire(GetModuleItemAcquired(), GetModuleItemAcquiredBy(),
                          GetModuleItemAcquiredFrom(), GetModuleItemAcquiredStackSize());
                break;

        // Item was activated ("activate item" or "unique power").
        //case X2_ITEM_EVENT_ACTIVATE:
        //        OnActivate(GetItemActivated(), GetItemActivatedTarget(),
        //                   GetItemActivatedTargetLocation(), GetItemActivator());
        //        break;

        // Item was equipped by a PC.
        case X2_ITEM_EVENT_EQUIP:
                OnEquip(GetPCItemLastEquipped(), GetPCItemLastEquippedBy());
                break;

        // Item is a weapon that just hit a target, or it is the armor of someone
        // who was just hit.
        //case X2_ITEM_EVENT_ONHITCAST:
        //        OnHit(PRCGetSpellCastItem(), PRCGetSpellTargetObject(), OBJECT_SELF);
        //        break;

        // A PC (or certain NPCs) cast a spell at the item.
        //case X2_ITEM_EVENT_SPELLCAST_AT:
        //        if ( OnSpellCast(PRCGetSpellTargetObject(), PRCGetSpellId(), OBJECT_SELF) )
        //            SetExecutedScriptReturnValue();
        //        break;

        // Item was unacquired.
        case X2_ITEM_EVENT_UNACQUIRE:
                OnUnacquire(GetModuleItemLost(), GetModuleItemLostBy());
                break;

        // Item was unequipped by a PC.
        case X2_ITEM_EVENT_UNEQUIP:
                OnUnequip(GetPCItemLastUnequipped(), GetPCItemLastUnequippedBy());
                break;
    }
}


// -----------------------------------------------------------------------------
// Support functions
// -----------------------------------------------------------------------------


// Dismounts the caller if needed and records the caller's current portrait.
// Dismounts require 1.0 seconds.
void Dismount();
void Dismount()
{
    if ( HorseGetIsMounted(OBJECT_SELF) )
        HorseDismount(FALSE, TRUE);
}


// Knocks oTarget down for fDuration seconds.
// Includes anti-polymorph code for those who may try to sneak one in.
void DoKnockdown(object oTarget, float fDuration);
void DoKnockdown(object oTarget, float fDuration)
{
    // De-polymorph.
    effect ePoly = GetFirstEffect(oTarget);
    while ( GetIsEffectValid(ePoly) )
    {
        if ( GetEffectType(ePoly) == EFFECT_TYPE_POLYMORPH )
            RemoveEffect(oTarget, ePoly);
        // Update the loop.
        ePoly = GetNextEffect(oTarget);
    }

    // The actual knockdown.
    // (Assigned to allow any polymorph effects to be cleared first.)
    AssignCommand(OBJECT_SELF, AlwaysAffect(DURATION_TYPE_TEMPORARY,
            SupernaturalEffect(EffectKnockdown()), oTarget, fDuration));
}


// Animates the caller as a result of successfully picking up the Crown.
void DoPossessionSpasm();
void DoPossessionSpasm()
{
    // Interrupt whatever is being done.
    ClearAllActions();
    ActionPlayAnimation(ANIMATION_LOOPING_SPASM, 1.0, 5.0);
    // This cannot be interrupted.
    ActionDoCommand(SetCommandable(TRUE));
    SetCommandable(FALSE);
}


// Transforms oTarget into a scorpion.
void DoTransform(object oTarget, object oItem);
void DoTransform(object oTarget, object oItem)
{
    // Abort if the someone managed to get rid of the item insanely fast.
    if ( GetItemInSlot(INVENTORY_SLOT_HEAD, oTarget) != oItem )
    {
        // Clear flags and other locals.
        DeleteLocalString(oItem, LV_PORTRAIT);
        DeleteLocalInt(oItem, LV_EQUIP_FLAG);
        SetItemCursedFlag(oItem, FALSE);
        return;
    }

    // Visual pizzazz.
    ApplyEffectToObject(DURATION_TYPE_INSTANT,
            EffectVisualEffect(VFX_FNF_MYSTICAL_EXPLOSION), oTarget);
    // Make the change.
    SetCreatureAppearanceType(oTarget, SCORP_APPEARANCE);
    SetPortraitResRef(oTarget, SCORP_PORTRAIT);
}


// Makes sure the equipped event stuck (was not stopped by stopswap), then
// implements the OnEquipped event.
void CheckEquipped(object oItem, object oEquippedBy)
{
    // Abort if the equipped event was cancelled.
    if ( GetItemInSlot(INVENTORY_SLOT_HEAD, oEquippedBy) != oItem )
        return;

    // Rember this was equipped (over server resets).
    SetLocalInt(oItem, LV_EQUIP_FLAG, TRUE);

    // Record the current portrait.
    SetLocalString(oItem, LV_PORTRAIT, GetPortraitResRef(oEquippedBy));

    // The PC is knocked down and transformed over the course of 10 seconds.
    DelayCommand(1.0, ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
                        EffectVisualEffect(VFX_DUR_GLOW_BLUE), oEquippedBy, 6.0));
    DelayCommand(3.5, DoKnockdown(oEquippedBy, 6.5));
    DelayCommand(6.0, DoTransform(oEquippedBy, oItem));
    // Sometime during the above, mounted PCs need to be thrown off their horse:
    DelayCommand(2.4, AssignCommand(oEquippedBy, Dismount())); // Give this 1.0+ seconds before the next delayed command.

    // And a little feedback mid-transformation.
    DelayCommand(0.0, FloatingTextStringOnCreature("You feel cold...", oEquippedBy, FALSE));
    DelayCommand(1.5, FloatingTextStringOnCreature("Very very cold....", oEquippedBy, FALSE));
    DelayCommand(3.0, FloatingTextStringOnCreature("The room is spinning....", oEquippedBy, FALSE));
    DelayCommand(4.5, FloatingTextStringOnCreature("Your clothes feel tight, constricting...", oEquippedBy, FALSE));

    // Getting rid of this item will now be difficult.
    SetItemCursedFlag(oItem, TRUE);
    SetLocalInt(oItem, "CURSED", 26);   // The caster level required to remove this curse.
                                        // Many "undispellable" builds get caster level 25,
                                        // so reward those that go one step further.
}


// Makes sure the unequipped event stuck (was not stopped by stopswap), then
// implements the OnUnequipped event.
void CheckUnequipped(object oItem, object oUnequippedBy, string sPortrait)
{
    // Abort if the unequipped event was cancelled.
    if ( GetItemInSlot(INVENTORY_SLOT_HEAD, oUnequippedBy) == oItem )
        return;

    // Restore appearance and portrait.
    SetCreatureAppearanceType(oUnequippedBy, GetRacialType(oUnequippedBy)); // Hacky, but works for playable races.
    SetPortraitResRef(oUnequippedBy, sPortrait);
    // Visual pizzazz.
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_BREACH), oUnequippedBy);
    // In case the item was destroyed while equipped, save some processing.
    if ( GetIsObjectValid(oItem) )
    {
        // Clear flags and other locals.
        DeleteLocalString(oItem, LV_PORTRAIT);
        DeleteLocalInt(oItem, LV_EQUIP_FLAG);
        SetItemCursedFlag(oItem, FALSE);
    }

    // This is a rough transformation.
    if ( !FortitudeSave(oUnequippedBy, 30) )
        DelayCommand(1.5, AssignCommand(oUnequippedBy,
            ApplyEffectToObject(DURATION_TYPE_INSTANT,
                                SupernaturalEffect(EffectDeath()), oUnequippedBy)));
}


// -----------------------------------------------------------------------------
// Event handlers
// -----------------------------------------------------------------------------


// oItem was acquired (by a PC or an NPC).
// Run by the module.
void OnAcquire(object oItem, object oAcquiredBy, object oTakenFrom, int nStackSize)
{
    int nPriors = GetLocalInt(oAcquiredBy, LV_POSSESSES + GetTag(oItem));

    // Only fire for PCs.
    if ( !GetIsPC(oAcquiredBy)  ||  GetIsDMPossessed(oAcquiredBy)  ||  GetIsDM(oAcquiredBy) )
        return;

    // Do not fire if this is module-re-entry.
    if ( GetLocalString(oItem, LV_OWNER) == GetName(oAcquiredBy)  &&
         GetLocalString(oItem, LV_PLAYER) == GetPCPlayerName(oAcquiredBy) )
    {
        // This is module re-entry after a server reset.
        // No will save, but the item count needs to be updated.
        SetLocalInt(oAcquiredBy, LV_POSSESSES + GetTag(oItem), nPriors+1);
        return;
    }

    // Possessing this item takes a lot of willpower.
    // Especially if the PC already has one.
    if ( WillSave(oAcquiredBy, 30 + 45*nPriors, SAVING_THROW_TYPE_DEATH) )
    {
        // Feedback and dramatics.
        FloatingTextStringOnCreature("A wave of power washes over you.", oAcquiredBy, FALSE);
        AssignCommand(oAcquiredBy, DoPossessionSpasm());
        // Record keeping.
        SetLocalInt(oAcquiredBy, LV_POSSESSES + GetTag(oItem), nPriors+1);
        SetLocalString(oItem, LV_OWNER, GetName(oAcquiredBy));
        SetLocalString(oItem, LV_PLAYER, GetPCPlayerName(oAcquiredBy));
    }
    else
    {
        // Failure means death and removal of the item.
        AssignCommand(oItem, ApplyEffectToObject(DURATION_TYPE_INSTANT,
                                SupernaturalEffect(EffectDeath()), oAcquiredBy));
        AssignCommand(oItem, DestroyObject(oItem)); // Done right after the PC is killed.
        // Drop the object. If taken from a chest (placeable), drop it back into
        // the chest. (Don't return it to creatures or stores.)
        if ( GetObjectType(oTakenFrom) == OBJECT_TYPE_PLACEABLE )
            CopyObject(oItem, GetLocation(oAcquiredBy), oTakenFrom);
        else
            CopyObject(oItem, GetLocation(oAcquiredBy));
    }
}


// oItem was activated ("activate item" or "unique power").
// Run by the module.
//void OnActivate(object oItem, object oTarget, location lTarget, object oActivator)
//{
//}


// oItem was equipped by a PC.
// Run by the module.
void OnEquip(object oItem, object oEquippedBy)
{
    // If this looks like a re-log or de-polymorph rather than a
    // player-initiated equipping, then abort.
    if ( GetLocalInt(oItem, LV_EQUIP_FLAG) )
        return;

    // Delay remaining processing in case the equip event gets aborted.
    DelayCommand(0.5, CheckEquipped(oItem, oEquippedBy));
}


// oItem is a weapon that just hit a target, or it is the armor of someone who
// was just hit by someone else's weapon.
// Run by the caster.
//void OnHit(object oItem, object oTarget, object oCaster)
//{
//}


// Someone cast a spell at oItem.
// This usually only fires if a PC cast the spell, but it also fires for
// DM-possessed NPCs and NPCs in an area with the "X2_L_WILD_MAGIC" local integer set.
//
// Return TRUE to prevent the spell script from firing.
// Return FALSE to proceed normally.
//
// This fires after the UMD check, module spellhook, item creation, and
// sequencer handlers decide they don't want to handle/interrupt this spell.
// This fires before the check to see if this is a spell that normally can
// target items (and before the spell script itself runs).
//
// Run by the caster.
//int OnSpellCast(object oItem, int nSpell, object oCaster)
//{
//    return FALSE;
//}


// oItem was unacquired/lost (by a PC or NPC).
// Run by the module.
void OnUnacquire(object oItem, object oLostBy)
{
    int nPriors = GetLocalInt(oLostBy, LV_POSSESSES + GetTag(oItem));

    // Update records.
    if ( nPriors > 0 )
        SetLocalInt(oLostBy, LV_POSSESSES + GetTag(oItem), nPriors-1);
    // I don't know the order in which the events fire when items are bartered,
    // so I'll just perform checks as possibly needed.
    if ( GetLocalString(oItem, LV_PLAYER) == GetPCPlayerName(oLostBy) )
    {
        SetLocalString(oItem, LV_OWNER, "");
        SetLocalString(oItem, LV_PLAYER, "");
    }
    // Should not be needed, but just in case:
    DeleteLocalInt(oItem, LV_EQUIP_FLAG);

    // Original portrait tracking/restoration.
    string sPortrait = GetLocalString(oItem, LV_PORTRAIT);
    if ( sPortrait != "" )
    {
        SetPortraitResRef(oLostBy, sPortrait);
        DeleteLocalString(oItem, LV_PORTRAIT);
    }
}


// oItem was unequipped by a PC.
// Run by the module.
void OnUnequip(object oItem, object oUnequippedBy)
{
    // Abort if this appears to be a polymorph starting.
    if ( GetAppearanceType(oUnequippedBy) != SCORP_APPEARANCE )
        return;

    // Delay the rest of the processing in case this unequip gets cancelled.
    string sPortrait = GetLocalString(oItem, LV_PORTRAIT);
    DelayCommand(0.5, CheckUnequipped(oItem, oUnequippedBy, sPortrait));
}

