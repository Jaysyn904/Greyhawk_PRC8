// Tag-based script for the elemental gems of ToEE.
// All four gems will use this script.
// Any changes to this script should probably also be made to the ee_deathorb script.

/* **********
 * OnAcquire  -- first time only, jump to the corresponding node.
 *
 * OnActivate -- socket gem into skull.
 * **********
 */


// -----------------------------------------------------------------------------
// This first part is standard and generic.
// There should be no need to edit it; just skip down to the next part.
// -----------------------------------------------------------------------------

#include "prc_inc_spells"
#include "x2_inc_switches"


// The individual event handlers.

void OnAcquire(object oItem, object oAcquiredBy, object oTakenFrom, int nStackSize);
void OnActivate(object oItem, object oTarget, location lTarget, object oActivator);
//void OnEquip(object oItem, object oEquippedBy);
//void OnHit(object oItem, object oTarget, object oCaster);
int  OnSpellCast(object oItem, int nSpell, object oCaster);
void OnUnacquire(object oItem, object oLostBy);
//void OnUnequip(object oItem, object oUnequippedBy);


// The main function.
void main()
{
    int nEvent = GetUserDefinedItemEventNumber();

    // Spells might continue to their spell scripts. All other events are
    // completely handled by this script.
    if ( nEvent != X2_ITEM_EVENT_SPELLCAST_AT )
        SetExecutedScriptReturnValue();

    // Determine which event triggered this script's execution.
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
        //case X2_ITEM_EVENT_EQUIP:
        //        OnEquip(GetPCItemLastEquipped(), GetPCItemLastEquippedBy());
        //        break;

        // Item is a weapon that just hit a target, or it is the armor of someone
        // who was just hit.
        //case X2_ITEM_EVENT_ONHITCAST:
        //        OnHit(PRCGetSpellCastItem(), PRCGetSpellTargetObject(), OBJECT_SELF);
        //        break;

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
        //case X2_ITEM_EVENT_UNEQUIP:
        //        OnUnequip(GetPCItemLastUnequipped(), GetPCItemLastUnequippedBy());
        //        break;
    }
}


// -----------------------------------------------------------------------------
// Event handlers
// -----------------------------------------------------------------------------
// This second part is where you add your desired functionality. Each event
// has its own function with relavant information passed as parameters.
// -----------------------------------------------------------------------------


#include "tk_inc_water"
#include "tk_utils"


// Local variable names.
const string LV_DID_JUMP_ONCE  = "EE_DID_JUMP_TO_NODE";
const string LV_SOCKET         = "EE_ORB_Socket_"; // Followed by the element name.
const string LV_CURRENT_SOCKET = "EE_ORB_SocketCurrent";
const string LV_FIRST_SOCKET   = "EE_ORB_SocketFirst"; // Contents will be in UPPER CASE.

// Some convenience constants to help prevent typos.
// The player does get to see these values sometimes, so keep them "pretty".
const string AIR   = "Air";
const string EARTH = "Earth";
const string FIRE  = "Fire";
const string WATER = "Water";
// This is the last "socket", filled if the other four are.
const string LAST_SOCKET = "All";

// The amount of fire resistance granted by socketing the fire gem.
const int FIRE_RESIST = 7;


// -----------------------------------------------------------------------------
// Prototypes

// Adds powers to the death orb based on the indicated element ("Air", "Earth",
// "Fire", or "Water").
// The indicated element's socket is to be flagged as in use by this function.
void AddPowers(object oOrb, string sElement);

// Jumps all party members of oParty who are within 50 feet to the indicated
// elemental node ("Air", "Earth", "Fire", or "Water").
void DoJump(object oParty, string sElement);

// Configures the death orb for jumping to the indicated elemental node ("Air",
// "Earth", "Fire", or "Water").
void SetJump(object oOrb, string sElement);


// -----------------------------------------------------------------------------
// oItem was acquired (by a PC or an NPC).
// Run by the module.
void OnAcquire(object oItem, object oAcquiredBy, object oTakenFrom, int nStackSize)
{
    // If this is being acquired for the first time.
    if ( !GetLocalInt(oItem, LV_DID_JUMP_ONCE) )
    {
        // Jump to the elemental node.
        // (The element type is stored in the item tag after this script's name and an underscore.)
        DoJump(oAcquiredBy, GetSubString(GetTag(oItem), 17, 16));

        // Flag this as having been done.
        SetLocalInt(oItem, LV_DID_JUMP_ONCE, TRUE);
    }
}


// -----------------------------------------------------------------------------
// oItem was activated ("activate item" or "unique power").
// Run by the module.
void OnActivate(object oItem, object oTarget, location lTarget, object oActivator)
{
    // The element type is stored in the tag after this script's name and an underscore.
    string sElement = GetSubString(GetTag(oItem), 17, 16);

    // Are we jumping?
    if ( oTarget == oActivator )
    {
        // Jumps can only be made from within the temple.
        string sName = GetName(GetArea(oActivator));
        string sCode = GetSubString(sName, 31, 2);
        if ( GetStringLeft(sName, 31) == "The Temple of Elemental Evil - "  &&
             // Exclude the broken tower, brigand tunnel, and the exterior ("A Ghastly Edifice of Evil").
             sCode != "Br"  &&  sCode != "A " )
            // Do the jump.
            DoJump(oActivator, sElement);
        else
            // It fizzled.
            FloatingTextStrRefOnCreature(83360, oActivator, FALSE); // "* Nothing happens *"
    }

    // Are we socketing into the Death Orb?
    else if ( GetTag(oTarget) == "EE_DeathOrb"  &&  GetItemPossessor(oTarget) == oActivator )
    {
        // Default the jump to this new element.
        SetJump(oTarget, sElement);
        // Add the powers to the orb.
        AddPowers(oTarget, sElement);
        // Special effects (similar to socketing armor/weapons).
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_LOS_EVIL_10), oActivator);
        AssignCommand(oActivator, PlaySound("gui_picklockopen"));
        // Consume the gem.
        DestroyObject(oItem);
    }

    // Bad target.
    else
        FloatingTextStrRefOnCreature(83384, oActivator, FALSE); // "* Failure - Invalid Target *"
}


// -----------------------------------------------------------------------------
// oItem was equipped by a PC.
// Run by the module.
//void OnEquip(object oItem, object oEquippedBy)
//{
//    // Default: do nothing.
//}


// -----------------------------------------------------------------------------
// oItem is a weapon that just hit a target, or it is the armor of someone who
// was just hit by someone else's weapon.
// Run by the caster.
//void OnHit(object oItem, object oTarget, object oCaster)
//{
//    // Default: do nothing.
//}


// -----------------------------------------------------------------------------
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
    // Default: just proceed normally.
    return FALSE;
}


// -----------------------------------------------------------------------------
// oItem was unacquired/lost (by a PC or NPC).
// Run by the module.
void OnUnacquire(object oItem, object oLostBy)
{
    // Default: do nothing.
}


// -----------------------------------------------------------------------------
// oItem was unequipped by a PC.
// Run by the module.
//void OnUnequip(object oItem, object oUnequippedBy)
//{
//    // Default: do nothing.
//}


// -----------------------------------------------------------------------------
// Other functions
// -----------------------------------------------------------------------------


// Adds powers to the death orb based on the indicated element ("Air", "Earth",
// "Fire", or "Water").
// The indicated element's socket is to be flagged as in use by this function.
void AddPowers(object oOrb, string sElement)
{
    // Safety check: prevent stacking
    if ( GetLocalInt(oOrb, LV_SOCKET + sElement) != 0 )
        return;

    // The number of sockets already filled affects what exactly needs to be done.
    int nPreviousSockets = GetLocalInt(oOrb, LV_SOCKET + AIR)   +
                           GetLocalInt(oOrb, LV_SOCKET + EARTH) +
                           GetLocalInt(oOrb, LV_SOCKET + FIRE)  +
                           GetLocalInt(oOrb, LV_SOCKET + WATER);

    // See if we need to add the ability to teleport and summon.
    if ( 0 == nPreviousSockets )
    {
        // First add activation.
        AddItemProperty(DURATION_TYPE_PERMANENT,
                        ItemPropertyCastSpell(IP_CONST_CASTSPELL_ACTIVATE_ITEM,
                                              IP_CONST_CASTSPELL_NUMUSES_UNLIMITED_USE),
                        oOrb);

        // Second, add the ability to summon an elemental.
        int nProp = 418;        // Summon air elemental.
        if ( sElement == EARTH )
            nProp = 420;        // Summon earth elemental.
        else if ( sElement == FIRE )
            nProp = 421;        // Summon fire elemental.
        else if ( sElement == WATER )
            nProp = 419;        // Summon water elemental.
        AddItemProperty(DURATION_TYPE_PERMANENT,
                        ItemPropertyCastSpell(nProp,
                                              IP_CONST_CASTSPELL_NUMUSES_4_USES_PER_DAY),
                        oOrb);
        // Record this element so the type of elemental can be changed later.
        SetLocalString(oOrb, LV_FIRST_SOCKET, GetStringUpperCase(sElement));
    }
    // See if we need to add directions for cycling elements.
    else if ( 1 == nPreviousSockets )
    {
        // Add directions to the end of the description.
        SetDescription(oOrb, GetDescription(oOrb) +
                       "\n\nTarget the orb with its activation ability to cycle elements. " +
                       "This affects both teleportation and summons (even though the " +
                       "name of the summoning item property will not be updated to match).");
    }
    // See if we have filled the orb.
    else if ( 3 == nPreviousSockets )
    {
        SetLocalInt(oOrb, LV_SOCKET + LAST_SOCKET, 1);
        SetJump(oOrb, LAST_SOCKET);
    }
    // Mark this socket as being filled.
    SetLocalInt(oOrb, LV_SOCKET + sElement, 1);


    // Add the additional abilities.
    if ( sElement == "Air" )
    {
        AddItemProperty(DURATION_TYPE_PERMANENT,
                        ItemPropertyCastSpell(IP_CONST_CASTSPELL_GUST_OF_WIND_10,
                                              IP_CONST_CASTSPELL_NUMUSES_1_USE_PER_DAY),
                        oOrb);
    }
    else if ( sElement == "Earth" )
    {
        AddItemProperty(DURATION_TYPE_PERMANENT,
                        ItemPropertyCastSpell(IP_CONST_CASTSPELL_EARTHQUAKE_20,
                                              IP_CONST_CASTSPELL_NUMUSES_1_USE_PER_DAY),
                        oOrb);
    }
    else if ( sElement == "Fire" )
    {
        AddItemProperty(DURATION_TYPE_PERMANENT,
                        ItemPropertyCastSpell(IP_CONST_CASTSPELL_FLAME_STRIKE_12,
                                              IP_CONST_CASTSPELL_NUMUSES_1_USE_PER_DAY),
                        oOrb);

        // Provides fire resistance.
        AssignCommand(oOrb, ApplyEffectToObject(DURATION_TYPE_PERMANENT,
            SupernaturalEffect(EffectDamageResistance(DAMAGE_TYPE_FIRE, FIRE_RESIST)),
            GetItemPossessor(oOrb)));
    }
    else if ( sElement == "Water" )
    {
        AddItemProperty(DURATION_TYPE_PERMANENT,
                        ItemPropertyCastSpell(IP_CONST_CASTSPELL_DROWN_15,
                                              IP_CONST_CASTSPELL_NUMUSES_1_USE_PER_DAY),
                        oOrb);

        // Allow water breathing.
        SetWaterBreatheFromItem(GetItemPossessor(oOrb));
    }
}



// Jumps all party members of oParty who are within 50 feet to the indicated
// elemental node ("Air", "Earth", "Fire", or "Water").
// NOTE: This area is larger than "colossal" (~33 feet).
void DoJump(object oParty, string sElement)
{
    // This next line is less complicated than in ee_deathorb because here
    // we do not need to account for teleporting out of the nodes.
    object oTarget = GetWaypointByTag("WP_EE_" + sElement + "Node");
    object oArea   = GetArea(oParty);
    effect eImpact = EffectVisualEffect(VFX_IMP_UNSUMMON);

    // Visual pizzazz.
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_LOS_EVIL_30),
                          GetLocation(oParty));

    // Loop through party members.
    object oPC = GetFirstFactionMember(oParty);
    while ( oPC != OBJECT_INVALID )
    {
        // Only teleport party members within 15 meters (about 50 feet).
        if ( GetArea(oPC) == oArea  &&  GetDistanceBetween(oParty, oPC) <= 15.0 )
        {
            // Jump with some visuals.
            ApplyEffectToObject(DURATION_TYPE_INSTANT, eImpact, oPC);
            DelayCommand(1.5 + Random(10)/10.0,
                AssignCommand(oPC, ClearAndJump(oTarget, TRUE)));
        }

        // Update the loop.
        oPC = GetNextFactionMember(oParty);
    }
}


// Configures the death orb for jumping to the indicated elemental node ("Air",
// "Earth", "Fire", "Water", or "All").
void SetJump(object oOrb, string sElement)
{
    // For ease of editing, we define the ResRef of the summons here:
    // (If you edit, remember to change ee_deathorb as well.)
    string sSummon = (sElement == LAST_SOCKET) ? "wogsumsucubusa01" :
                                                 "X1_S_" + sElement + "Small";
    // Get the element (in CAPS) corresponding to the summon ability.
    string sFirstElement = GetLocalString(oOrb, LV_FIRST_SOCKET);

    // Record the element.
    SetLocalString(oOrb, LV_CURRENT_SOCKET, sElement);
    // Set the summons.
    SetLocalString(oOrb, "X1_SUMMON_" + sFirstElement, sSummon);

    // Inform the player.
    if ( sElement != "" )
        SetName(oOrb, GetName(oOrb, TRUE) + " - " + sElement);
    else
        SetName(oOrb, "");
}
