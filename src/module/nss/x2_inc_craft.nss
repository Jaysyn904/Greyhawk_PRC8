//::///////////////////////////////////////////////
//:: x2_inc_craft
//:: 
//:://////////////////////////////////////////////
/*

    Module crafting catch-all

*/
//:://////////////////////////////////////////////

#include "prc_x2_itemprop"
#include "x2_inc_switches"
#include "prc_x2_craft"
#include "prc_inc_spells"


const int     X2_CI_BREWPOTION_MAXLEVEL       = 3;                      // Max Level for potions
const int     X2_CI_BREWPOTION_COSTMODIFIER   = 50;                     // gp Brew Potion XPCost Modifier

// Scribe Scroll related constants
const int     X2_CI_SCRIBESCROLL_COSTMODIFIER   = 25;                 // Scribescroll Cost Modifier

// Craft Wand related constants
const int     X2_CI_CRAFTWAND_MAXLEVEL       = 4;
const int     X2_CI_CRAFTWAND_COSTMODIFIER   = 750;


// New constants for my Craft Magic revisions. -- Krit
const string  TK_CRAFTMAGIC_2DA = "tk_craft_magic";         // The Krit's craft magic .2da file.
const string  TK_CRAFTMAGIC_TAG = "TK_CRAFT_MAGIC_0";       // The beginning of the tag of a crafted magic item.
const string  TK_CRAFTMAGIC_LEVEL = "TK_CRAFT_MAGIC_Level"; // Local variable to lower caster level.
const int     TK_WIZARD_SORCERER_SHARE = TRUE;             // Set this to TRUE if you want wizards to craft items usable by sorcerers and vice versa.

// -----------------------------------------------------------------------------
// Auxiliary function to identify the column group in TK_SCROLL_2DA to use.
// nSpellID is the spell to look up.
// nCasterLevel is the caster level to approximate.
// -----------------------------------------------------------------------------
string TK_Get2DAColumnGroup(int nSpellID, int nCasterLevel)
{
    // Find the .2da columns corresponding to the caster level.
    int nGroup = StringToInt(Get2DAString(TK_CRAFTMAGIC_2DA, "NumProps", nSpellID));
    int nLevelMin = StringToInt(Get2DAString(TK_CRAFTMAGIC_2DA, "Level" + IntToString(nGroup), nSpellID));
    // Loop until we find valid data.
    while ( nGroup > 1  &&  nLevelMin == 0 )
        nLevelMin = StringToInt(Get2DAString(TK_CRAFTMAGIC_2DA, "Level" + IntToString(--nGroup), nSpellID));
    // Loop until we find the right range.
    while ( nGroup > 1  &&  nLevelMin > nCasterLevel )
        nLevelMin = StringToInt(Get2DAString(TK_CRAFTMAGIC_2DA, "Level" + IntToString(--nGroup), nSpellID));

    // Return what we found.
    return IntToString(nGroup);
}


// -----------------------------------------------------------------------------
// Looks through oHolder's inventory for an item created from blueprint sResRef
// with the tag sTag.
// If found, attempts to increase the stack size by 1.
// If successful, returns the increased stack.
// If failed, looks for another such item.
// If no increasable stack is found, returns OBJECT_INVALID.
// -----------------------------------------------------------------------------
object TK_IncrementPartialStack(string sResRef, string sTag, object oHolder = OBJECT_SELF)
{
    // Loop through oHolder's inventory.
    object oItem = GetFirstItemInInventory(oHolder);
    while ( GetIsObjectValid(oItem) )
    {
        // Look for the right blueprint and tag.
        if ( GetResRef(oItem) == sResRef  &&  GetTag(oItem) == sTag )
        {
            // Try to increase the stack size.
            int nSize = GetItemStackSize(oItem);
            SetItemStackSize(oItem, nSize + 1);

            // See if successful.
            if ( GetItemStackSize(oItem) == nSize + 1 )
                return oItem;
        }
        oItem = GetNextItemInInventory(oHolder);
    }

    // Failed to find a partial stack.
    return OBJECT_INVALID;
}






// -----------------------------------------------------------------------------
// This function handles the actual creating of crafted magic items.
// The only check this makes is for optional material components.
//
// nSpellID is the ID of the spell that was cast.
// sColumnGroup is the group of columns in TK_CRAFTMAGIC_2DA to be used.
// sResRefColumn is the column in TK_CRAFTMAGIC_2DA containing the preferred blueprint.
// sDefaultResRef is the blueprint used if there is no preferred blueprint.
// bClassRestricted indicates if the resulting item should be restricted by class.
// nCharges is the number of charges to give the resulting item.
//          If 0, charges are not set.
//          Should be 0 for stackable items (scrolls, potions).
//
// If successful, the crafted item is returned.
// On failure, OBJECT_INVALID is returned.
// -----------------------------------------------------------------------------
object TK_CICraftMagic(int nSpellID, string sColumnGroup, string sResRefColumn, string sDefaultResRef, int bClassRestricted, int nCharges)
{
    // RETRIEVE CONSTRUCTION INFO (mostly from the 2da):

    // Get the blueprint to use.
    string sResRef = Get2DAString(TK_CRAFTMAGIC_2DA, sResRefColumn, nSpellID);
    if ( sResRef == "" )
        sResRef = sDefaultResRef;

    // Get the spell-casting item property.
    int nIPSpell = StringToInt(Get2DAString(TK_CRAFTMAGIC_2DA, "IProp" + sColumnGroup, nSpellID));
    // Retrieve the item property's caster level as a string for later use.
    string sLevel = Get2DAString(TK_CRAFTMAGIC_2DA, "Level" + sColumnGroup, nSpellID);

    // Determine the class-limitation item property to add.
    int nIPClass = -1;
    if ( bClassRestricted )
        switch ( GetLastSpellCastClass() )
        {
            case CLASS_TYPE_BARD:     nIPClass = IP_CONST_CLASS_BARD;     break;
            case CLASS_TYPE_CLERIC:   nIPClass = IP_CONST_CLASS_CLERIC;   break;
            case CLASS_TYPE_DRUID:    nIPClass = IP_CONST_CLASS_DRUID;    break;
            case CLASS_TYPE_PALADIN:  nIPClass = IP_CONST_CLASS_PALADIN;  break;
            case CLASS_TYPE_RANGER:   nIPClass = IP_CONST_CLASS_RANGER;   break;
            case CLASS_TYPE_SORCERER: nIPClass = IP_CONST_CLASS_SORCERER; break;
            case CLASS_TYPE_WIZARD:   nIPClass = IP_CONST_CLASS_WIZARD;   break;
        }


    // POSSIBLE ABORT BEFORE CONSUMING REAGENT:

    // Check for invalid data.
    if ( sResRef == ""  ||  ( nIPSpell == 0  &&  nSpellID != 0 ) )
    {
        // Inform the player of a problem.
        FloatingTextStrRefOnCreature(84544, OBJECT_SELF); // "* Failure - This spell is not supported on wands, scrolls or potions *"
        // Log the problem and abort.
        WriteTimestampedLogEntry(
            "prc_x2_craft::TK_CICraftMagic failed - SpellID: " + IntToString (nSpellID) +
            "; blueprint: " + sResRef + "; column group: " + sColumnGroup +
            "; ItemProp: " + IntToString(nIPSpell) + ".");
        return OBJECT_INVALID;
    }


    // CHECK FOR CONSUMABLES:

    // Handle optional material components.
    // (Currently, Harm, Time Stop, and True Seeing require dragon's blood.)
    string sMatCompTag = Get2DAString(TK_CRAFTMAGIC_2DA, "MatComp", nSpellID);
    if ( sMatCompTag != "" )
    {
        // See if player has the required component.
        object oMatComp = GetItemPossessedBy(OBJECT_SELF, sMatCompTag);
        if ( oMatComp == OBJECT_INVALID )
        {
            // No component; inform player and abort.
            FloatingTextStrRefOnCreature(83374, OBJECT_SELF);
            return OBJECT_INVALID;
        }
        // Consume the material component.
        DestroyObject(oMatComp);
    }


    // ITEM CREATION:

    // Construct a tag to prevent early stacking.
    // (The tag is unique for each class/spell/level combo.)
    string sTag = TK_CRAFTMAGIC_TAG + IntToString(nIPSpell) + "_0" +
                  IntToString(abs(nIPClass)) + "_0" + sLevel;

    // Check for a stack that can be increased in size (and increment it).
    object oCrafted = TK_IncrementPartialStack(sResRef, sTag);
    if ( oCrafted == OBJECT_INVALID )
    {
        // Create an item (with the correct description).
        oCrafted = CreateItemOnObject(sResRef, OBJECT_SELF, 1, sTag);

        // Check for an item creation error.
        if ( oCrafted == OBJECT_INVALID )
        {
            // Log the error and abort.
            WriteTimestampedLogEntry(
                "prc_x2_craft::TK_CICraftMagic failed - SpellID: " + IntToString (nSpellID) +
                "; blueprint: '" + sResRef + "'.");
            return OBJECT_INVALID;
        }

        // Rename the item.
        string sName = GetName(oCrafted, TRUE);
        if ( sResRef == sDefaultResRef )
            // Since this is the default item, add the spell name.
            sName += ": " + GetStringByStrRef(StringToInt(Get2DAString("spells", "Name", nSpellID)));
        sName += " (" + sLevel + ")";
        SetName(oCrafted, sName);

        // Clear the item's properties.
        itemproperty ipTemp = GetFirstItemProperty(oCrafted);
        while ( GetIsItemPropertyValid(ipTemp) )
        {
            RemoveItemProperty(oCrafted, ipTemp);
            ipTemp = GetNextItemProperty(oCrafted);
        }

        // Set the charges and item property number of uses.
        // (Uses then redefines nCharges.)
        if ( nCharges == 0 )
            // Single use item.
            nCharges = IP_CONST_CASTSPELL_NUMUSES_SINGLE_USE;
        else
        {
            SetItemCharges(oCrafted, nCharges);
            nCharges = IP_CONST_CASTSPELL_NUMUSES_1_CHARGE_PER_USE;
        }
        // Add the spell-casting item property (with the redefined nCharges).
        AddItemProperty(DURATION_TYPE_PERMANENT,
                        ItemPropertyCastSpell(nIPSpell, nCharges), oCrafted);

        if ( nIPClass >= 0 )
        {
            // Add the class-limitation item property.
            AddItemProperty(DURATION_TYPE_PERMANENT,
                            ItemPropertyLimitUseByClass(nIPClass), oCrafted);

            if ( TK_WIZARD_SORCERER_SHARE )
            {
                // Allow sorcerers and wizards to use each other's items.
                if ( nIPClass == IP_CONST_CLASS_WIZARD )
                    AddItemProperty(DURATION_TYPE_PERMANENT,
                                    ItemPropertyLimitUseByClass(IP_CONST_CLASS_SORCERER),
                                    oCrafted);
                else if ( nIPClass == IP_CONST_CLASS_SORCERER )
                    AddItemProperty(DURATION_TYPE_PERMANENT,
                                    ItemPropertyLimitUseByClass(IP_CONST_CLASS_WIZARD),
                                    oCrafted);
            }
        }
    }//if ( oCrafted == OBJECT_INVALID ) (no partial stack found)

    // Return the item.
    return oCrafted;
}


// -----------------------------------------------------------------------------
// Returns TRUE if the player used the last spell to craft a magic item.
// TK -- merge of the scroll, potion, and wand routines.
//
// oSpellTarget is the item to be crafted from.
// -----------------------------------------------------------------------------
int TK_CICraftCheckCraftMagic(object oSpellTarget)
{
    // Info about the spell.
    int nSpellID = PRCGetSpellId();
    int nSpellLevel = CIGetSpellInnateLevel(nSpellID, TRUE);  // accesses X2_CI_CRAFTING_SP_2DA

    // Allow the caster level to be reduced by a local variable on the target.
    int nCasterLevel = GetLocalInt(oSpellTarget, TK_CRAFTMAGIC_LEVEL);
    if ( nCasterLevel == 0  ||  nCasterLevel > GetCasterLevel(OBJECT_SELF) )
        nCasterLevel = GetCasterLevel(OBJECT_SELF);

    // Parameters to be set based on the type of crafting.
    int nFeat = -1;
    int nCantUseStrRef = 0;
    int nMaxLevel = 0;
    int nMaxLevelStrRef = 0;
    int nCostModifier = 1;
    string sDefaultResRef = "";
    string sResRefColumn = "";
    int bClassRestricted = FALSE;
    int nCharges = 0;
	int nID = PRCGetSpellId();
	int nLevel = CIGetSpellInnateLevel(nID,TRUE);

    // -------------------------------------------------------------------------
    // Set parameters based on target's base item type.
    // -------------------------------------------------------------------------
    switch ( GetBaseItemType(oSpellTarget) )
    {
        case BASE_ITEM_BLANK_POTION:
        {
			nFeat = X2_CI_BREWPOTION_FEAT_ID;
			nCantUseStrRef = 83450; // "This spell can not be used with the Brew Potion feat"
				 
			int nPotionMaxLevel = GetPRCSwitch(IntToString(X2_CI_BREWPOTION_MAXLEVEL));
			if(nPotionMaxLevel == 0)
			nPotionMaxLevel = 3;

			nMaxLevel = nPotionMaxLevel;
			nMaxLevelStrRef = 76416;// "* Failure - potions can not hold spells higher than level 3 *"
			
			int nCostModifier = GetPRCSwitch(IntToString(X2_CI_BREWPOTION_COSTMODIFIER));
			if(nCostModifier == 0)
			nCostModifier = 50;
		
			//nCostModifier = X2_CI_BREWPOTION_COSTMODIFIER;
			sDefaultResRef = X2_CI_BREWPOTION_NEWITEM_RESREF;
			sResRefColumn = "BasePotion";
			bClassRestricted = FALSE;
			nCharges = 0;
			break;
		}	

        case BASE_ITEM_BLANK_SCROLL:
        {
			nFeat = X2_CI_SCRIBESCROLL_FEAT_ID;
			nCantUseStrRef = 83451; // "This spell can not be used with the Scribe Scroll feat"
			nMaxLevel = 10;
			nMaxLevelStrRef = 0;
			
			int  nLevel    = CIGetSpellInnateLevel(nID,TRUE);
			int nCostModifier = GetPRCSwitch(IntToString(X2_CI_SCRIBESCROLL_COSTMODIFIER));
			if(nCostModifier == 0)
			nCostModifier = 25;

			//nCostModifier = X2_CI_SCRIBESCROLL_COSTMODIFIER;
			sDefaultResRef = X2_CI_SCRIBESCROLL_NEWITEM_RESREF;
			sResRefColumn = "BaseScroll";
			bClassRestricted = TRUE;
			nCharges = 0;
			break;
		}
		
        case BASE_ITEM_BLANK_WAND:
        {       
			nFeat = X2_CI_CRAFTWAND_FEAT_ID;
			nCantUseStrRef = 83452; // "This spell can not be used with the Craft Wand feat"
				
			int nMaxLevel = GetPRCSwitch(IntToString((X2_CI_CRAFTWAND_MAXLEVEL)));
			if(nMaxLevel == 0)
				nMaxLevel = 4;
			if (nLevel > nMaxLevel)
			{
				FloatingTextStrRefOnCreature(83623, OBJECT_SELF);
				return TRUE;
			}
			//nMaxLevel = X2_CI_CRAFTWAND_MAXLEVEL;
			nMaxLevelStrRef = 83623;// "* Failure! - wands can not hold spells higher than level 4 *"
			
			int nCostMod = GetPRCSwitch(IntToString(X2_CI_CRAFTWAND_COSTMODIFIER));
			if(nCostMod == 0)
				nCostMod = 750;
			nCostModifier = CIGetCraftGPCost(nLevel, nCostMod, PRC_CRAFT_WAND_CASTER_LEVEL);
			//nCostModifier = X2_CI_CRAFTWAND_COSTMODIFIER;
			sDefaultResRef = X2_CI_CRAFTWAND_NEWITEM_RESREF;
			sResRefColumn = "BaseWand";
			bClassRestricted = TRUE;
			if (GetModuleSwitchValue(MODULE_SWITCH_ENABLE_CRAFT_WAND_50_CHARGES))
				nCharges = 50;
			else
				nCharges = nCasterLevel + d20();
			break;
		}
        // Additional magic crafting types can be defined here.

        default:// Unrecognized type of crafting. Abort without crafting.
                return FALSE;
    }

    // -------------------------------------------------------------------------
    // Make sure we have the required feat.
    // -------------------------------------------------------------------------
    if ( !GetHasFeat(nFeat, OBJECT_SELF) )
    {
        // Failure. Inform player and abort.
        FloatingTextStrRefOnCreature(40487, OBJECT_SELF); // "* Failure  - You do not have the necessary feat to enchant this item *"
        return TRUE;
    }

    // -------------------------------------------------------------------------
    // Make sure the spell is allowed to be used with the  feat.
    // -------------------------------------------------------------------------
    if ( CIGetIsSpellRestrictedFromCraftFeat(nSpellID, nFeat) ) // accesses X2_CI_CRAFTING_SP_2DA
    {
        // Failure. Inform player and abort.
        FloatingTextStrRefOnCreature(nCantUseStrRef, OBJECT_SELF);
        return TRUE;
    }


    // -------------------------------------------------------------------------
    // Make sure spell is below maximum.
    // -------------------------------------------------------------------------
    if ( nSpellLevel > nMaxLevel )
    {
        // Failure. Inform player and abort.
        FloatingTextStrRefOnCreature(nMaxLevelStrRef, OBJECT_SELF);
        return TRUE;
    }

    // -------------------------------------------------------------------------
    // Determine the columns in TK_CRAFTMAGIC_2DA to use.
    // Located below other .2da access points to optimize .2da caching.
    // -------------------------------------------------------------------------
    string sColumnGroup = TK_Get2DAColumnGroup(nSpellID, nCasterLevel); // accesses TK_SCROLL_2DA

    // -------------------------------------------------------------------------
    // Retrieve the caster level that will be given to the item.
    // -------------------------------------------------------------------------
    int nItemLevel = StringToInt(Get2DAString(TK_CRAFTMAGIC_2DA, "Level" + sColumnGroup, nSpellID));
    // Minimum level is 1.
    if ( nItemLevel < 1 )
        nItemLevel = 1;

    // -------------------------------------------------------------------------
    // XP/GP Cost Calculation
    // -------------------------------------------------------------------------
    int nGoldCost = nSpellLevel * nItemLevel * nCostModifier;
    int nExperienceCost = (nGoldCost + 24) / 25; // 4% of gold cost, rounded up.
    int nNewXP = GetXP(OBJECT_SELF) - nExperienceCost;

    // -------------------------------------------------------------------------
    // Does Player have enough gold?
    // -------------------------------------------------------------------------
     if ( GetGold(OBJECT_SELF) < nGoldCost )
    {
        // Failure. Inform player and abort.
        FloatingTextStrRefOnCreature(3786, OBJECT_SELF); // "* Failure! - You do not possess enough gold to create that item *"
        return TRUE;
    }

    // -------------------------------------------------------------------------
    // Does player have enough XP?
    // -------------------------------------------------------------------------
    int nHD = GetHitDice(OBJECT_SELF);
    int nMinXPForLevel = ((nHD * (nHD - 1)) / 2) * 1000;
    if ( nMinXPForLevel > nNewXP  ||  nNewXP == 0 )
    {
        // Failure. Inform player and abort.
         FloatingTextStrRefOnCreature(3785, OBJECT_SELF); // "* Failure - Not enough XP to create that item *"
         return TRUE;
    }

    // -------------------------------------------------------------------------
    // Here we craft the item
    // -------------------------------------------------------------------------
    object oCrafted = TK_CICraftMagic(nSpellID, sColumnGroup, sResRefColumn,    // accesses TK_SCROLL_2DA, then possibly spells.2da
                                      sDefaultResRef, bClassRestricted, nCharges);

    // -------------------------------------------------------------------------
    // Verify Results
    // -------------------------------------------------------------------------
    if ( !GetIsObjectValid(oCrafted) )
    {
        // Failure. Inform player and abort.
        FloatingTextStrRefOnCreature(76417, OBJECT_SELF); // "* Failure - Item creation not successful! *"
        return TRUE;
    }

    // Some scrolls are not identified ... fix that here
    SetIdentified(oCrafted, TRUE);
    // Make player pay gold and experience.
    TakeGoldFromCreature(nGoldCost, OBJECT_SELF, TRUE);
    SetXP(OBJECT_SELF, nNewXP);
    // Remove the source item and inform player.
    DestroyObject (oSpellTarget);
    FloatingTextStrRefOnCreature(8502, OBJECT_SELF); // "* Success - Item created! *"
    return TRUE;
}


//:: void main(){}