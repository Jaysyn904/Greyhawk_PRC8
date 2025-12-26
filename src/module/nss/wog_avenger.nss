// Tag-based script template.
// This is intended to be a starting point for writing an item's tag-based script.
// Copy this to a script whose name is the tag of the item in question.
// Edit the event handlers (scroll down to find them) as desired.


#include "x2_inc_switches"
//#include "x2_i0_spells"
#include "prc_inc_spells"

int dbg = TRUE;

// The individual event handlers.
// These are the functions you will be editing. They are defined after the main function.

void OnAcquire(object oItem, object oAcquiredBy, object oTakenFrom, int nStackSize);
void OnActivate(object oItem, object oTarget, location lTarget, object oActivator);
void OnEquip(object oItem, object oEquippedBy);
void OnHit(object oItem, object oTarget, object oCaster);
int  OnSpellCast(object oItem, int nSpell, object oCaster);
void OnUnacquire(object oItem, object oLostBy);
void OnUnequip(object oItem, object oUnequippedBy);

void AddAvengerProps(object pc, object wpn, int paladin, int epic);
void RemoveAvengerProps(object wpn);

// The main function.
void main()
{
    int nEvent = GetUserDefinedItemEventNumber();

    // Spells might continue to their spell scripts. All other events are
    // completely handled by this script.
    if ( nEvent != X2_ITEM_EVENT_SPELLCAST_AT )
        SetExecutedScriptReturnValue();

    // Determine which event triggered this script's execution.
    // Unhandled events can be commented out for efficiency.
    switch ( nEvent )
    {
        // Item was acquired.
        case X2_ITEM_EVENT_ACQUIRE:
                OnAcquire(GetModuleItemAcquired(), GetModuleItemAcquiredBy(),
                          GetModuleItemAcquiredFrom(), GetModuleItemAcquiredStackSize());
                break;

        // Item was activated ("activate item" or "unique power").
        case X2_ITEM_EVENT_ACTIVATE:
                OnActivate(GetItemActivated(), GetItemActivatedTarget(),
                           GetItemActivatedTargetLocation(), GetItemActivator());
                break;

        // Item was equipped by a PC.
        case X2_ITEM_EVENT_EQUIP:
                OnEquip(GetPCItemLastEquipped(), GetPCItemLastEquippedBy());
                break;

        // Item is a weapon that just hit a target, or it is the armor of someone
        // who was just hit.
        case X2_ITEM_EVENT_ONHITCAST:
                OnHit(PRCGetSpellCastItem(), PRCGetSpellTargetObject(), OBJECT_SELF);
                break;

        // A PC (or certain NPCs) cast a spell at the item.
        case X2_ITEM_EVENT_SPELLCAST_AT:
                if ( OnSpellCast(PRCGetSpellTargetObject(), PRCGetSpellId(), OBJECT_SELF) )
                    SetExecutedScriptReturnValue();
                break;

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
// Event handlers
// -----------------------------------------------------------------------------


// oItem was acquired (by a PC or an NPC).
// Run by the module.
void OnAcquire(object oItem, object oAcquiredBy, object oTakenFrom, int nStackSize)
{
}


// oItem was activated ("activate item" or "unique power").
// Run by the module.
void OnActivate(object oItem, object oTarget, location lTarget, object oActivator)
{
}


// oItem was equipped by a PC.
// Run by the module.
void OnEquip(object oItem, object oEquippedBy)
{

    int paladin = GetLevelByClass(CLASS_TYPE_PALADIN, oEquippedBy);
    int epic = GetHasFeat(FEAT_EPIC_PALADIN, oEquippedBy);
    if (dbg) PrintString("[wog_avenger] paladin: " + IntToString(paladin) + " epic: " + IntToString(epic));
    if (paladin > 5)
        AddAvengerProps(oEquippedBy, oItem, paladin, epic);
}


// oItem is a weapon that just hit a target, or it is the armor of someone who
// was just hit by someone else's weapon.
// Run by the caster.
void OnHit(object oItem, object oTarget, object oCaster)
{
}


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
int OnSpellCast(object oItem, int nSpell, object oCaster)
{
    switch(nSpell)
    {
        case SPELL_BLESS_WEAPON:
        case SPELL_DEAFENING_CLANG:
            return FALSE; // allow
    }

    // deny all other enhance spells/dispells
    SendMessageToPC(oCaster, "The "+GetName(oItem)+" cannot be enhanced by that spell.");
    return TRUE;
}


// oItem was unacquired/lost (by a PC or NPC).
// Run by the module.
void OnUnacquire(object oItem, object oLostBy)
{
    RemoveAvengerProps(oItem);
}


// oItem was unequipped by a PC.
// Run by the module.
void OnUnequip(object oItem, object oUnequippedBy)
{
    RemoveAvengerProps(oItem);
}

void RemoveAvengerProps(object wpn)
{
    if (dbg) PrintString("[wog_avenger] START RemoveAvengerProps");
    itemproperty ip = GetFirstItemProperty(wpn);
    while ( GetIsItemPropertyValid(ip) )
    {
        if ( GetItemPropertyDurationType(ip) == DURATION_TYPE_TEMPORARY )
        {
            if (dbg) PrintString("[wog_avenger] RemoveAvengerProps: removing");
            RemoveItemProperty(wpn, ip);
        }
        ip = GetNextItemProperty(wpn);
    }
    if (dbg) PrintString("[wog_avenger] DONE RemoveAvengerProps");
}

void AddAvengerProps(object pc, object wpn, int paladin, int epic)
{
    if (dbg) PrintString("[wog_avenger] START AddAvengerProps");
    float dur = HoursToSeconds(100);
    int enhance = paladin/3;

    int dmg = 0;
    if (enhance == 2)
        dmg = IP_CONST_DAMAGEBONUS_1d4;
    if (enhance == 3)
        dmg = IP_CONST_DAMAGEBONUS_1d6;
    else if (enhance == 4)
        dmg = IP_CONST_DAMAGEBONUS_1d8;
    else if (enhance == 5)
        dmg = IP_CONST_DAMAGEBONUS_1d10;

    itemproperty ip;

    if (dmg > 0) // && enhance > 1
    {
        if (dbg) PrintString("[wog_avenger] AddAvengerProps: enhance " + IntToString(enhance));
        ip = ItemPropertyEnhancementBonus(enhance);
        AddItemProperty(DURATION_TYPE_TEMPORARY, ip, wpn, dur);

        if (dbg) PrintString("[wog_avenger] AddAvengerProps: divine damage "  + IntToString(dmg));
        if (epic)
            ip = ItemPropertyDamageBonus(IP_CONST_DAMAGETYPE_DIVINE, dmg);
        else
            ip = ItemPropertyDamageBonusVsAlign(IP_CONST_ALIGNMENTGROUP_EVIL, IP_CONST_DAMAGETYPE_DIVINE, dmg);
        AddItemProperty(DURATION_TYPE_TEMPORARY, ip, wpn, dur);

        ip = ItemPropertyVisualEffect(ITEM_VISUAL_HOLY);
        AddItemProperty(DURATION_TYPE_TEMPORARY, ip, wpn, dur);
    }

    if (epic)
    {
        if (dbg) PrintString("[wog_avenger] AddAvengerProps: magical defense - skip");
        // NOTE: because this prop get added in the OnEquip event, this would really
        //       once per equip ~ infinite
        //int mantle = IP_CONST_CASTSPELL_SPELL_MANTLE_13;
        //if (paladin >= 30)
        //    num = IP_CONST_CASTSPELL_GREATER_SPELL_MANTLE_17;
        //ip = ItemPropertyCastSpell(mantle, IP_CONST_CASTSPELL_NUMUSES_SINGLE_USE);
        //AddItemProperty(DURATION_TYPE_TEMPORARY, ip, wpn, dur);
    }

    effect e = EffectVisualEffect(VFX_IMP_GOOD_HELP);
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, e, pc, 4.0f);

    if (dbg) PrintString("[wog_avenger] DONE AddAvengerProps");
}

