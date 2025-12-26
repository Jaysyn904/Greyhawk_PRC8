//------------------------------------------------------------------------------
// x2_pc_umdcheck
//------------------------------------------------------------------------------
#include "x2_inc_switches"
// -----------------------------------------------------------------------------
//  SETTINGS
// -----------------------------------------------------------------------------

// Setting the following to TRUE means a UMD check is needed if the user lacks
// sufficient casting stat. (i.e. Wisdom, Intelligence, or Charisma < 10 + spell level)
const int ENFORCE_ABILITY_MINIMUM = TRUE;

// Setting the following to TRUE means the unmodified ability score will be used
// for the check. (i.e. does nothing if the above constant is FALSE).
const int USE_BASE_ABILITY = FALSE;


// -----------------------------------------------------------------------------
//  FUNCTIONS
// -----------------------------------------------------------------------------


// Returns TRUE if oUser's casting ability for class nClass is at least
// 10 + nSpellLevel.
int CheckAbility(object oUser, int nClass, int nSpellLevel);
int CheckAbility(object oUser, int nClass, int nSpellLevel)
{
    int nAbility = -1; // Invalid ability.
    switch ( nClass )
    {
        case CLASS_TYPE_WIZARD:
                nAbility = ABILITY_INTELLIGENCE;
                break;

        case CLASS_TYPE_CLERIC:
        case CLASS_TYPE_DRUID:
        case CLASS_TYPE_PALADIN:
        case CLASS_TYPE_RANGER:
                nAbility = ABILITY_WISDOM;
                break;

        case CLASS_TYPE_BARD:
        case CLASS_TYPE_SORCERER:
                nAbility = ABILITY_CHARISMA;
                break;

        default:
                // No other classes have a casting stat. Assume we passed.
                return TRUE;
    }

    return 10 + nSpellLevel <= GetAbilityScore(oUser, nAbility, USE_BASE_ABILITY);
}


// Returns TRUE if oUser is able to use oItem based on class, and if oItem
// has class restrictions, then oUser's casting ability is at least
// 10 + nSpellLevel.
int CheckClassAndAbilityMatch(object oUser, object oItem, int nSpellLevel);
int CheckClassAndAbilityMatch(object oUser, object oItem, int nSpellLevel)
{
    int nClass1 = GetClassByPosition(1, oUser);
    int nClass2 = GetClassByPosition(2, oUser);
    int nClass3 = GetClassByPosition(3, oUser);
    int nItemClass = CLASS_TYPE_INVALID;
    int bNoRestrictionFound = TRUE;

    itemproperty ipRestriction = GetFirstItemProperty(oItem);
    while ( GetIsItemPropertyValid(ipRestriction) )
    {
        switch ( GetItemPropertyType(ipRestriction) )
        {
            case ITEM_PROPERTY_USE_LIMITATION_CLASS:
                    bNoRestrictionFound = FALSE;
                    // See if oUser matches the class.
                    nItemClass = GetItemPropertySubType(ipRestriction);
                    if ( nItemClass == nClass1  ||  nItemClass == nClass2  ||
                         nItemClass == nClass3 )
                        // User is allowed to use this scroll. Check ability.
                        if ( !ENFORCE_ABILITY_MINIMUM  ||
                             CheckAbility(oUser, nItemClass, nSpellLevel) )
                            // We matched!
                            return TRUE;
                    break;
        }

        ipRestriction = GetNextItemProperty(oItem);
    }

    // We did not match any found class restrictions.
    // Therefore we only matched the item if no restrictions were found.
    return bNoRestrictionFound;
}

// Performs the UMD check for using a scroll.
// Note: There is no UMD roll if the UMD is overcoming racial or alignment
// restrictions, but not class restrictions.
int X2_UMD();
int X2_UMD()
{
    // The following variables will be defined later.
    // They are listed here for clarity, and defined as needed for efficiency.
    // object oUser = OBJECT_SELF;
    // object oItem = PRCGetSpellCastItem();
    // int nInnateLevel = StringToInt(Get2DAString("des_crft_spells", "Level", PRCGetSpellId()));


    // -------------------------------------------------------------------------
    //  1: Check the switch is enabled
    // -------------------------------------------------------------------------
    if ( !GetModuleSwitchValue(MODULE_SWITCH_ENABLE_UMD_SCROLLS) )
        // UMD Scrolls are not being used
        return TRUE;

    // -------------------------------------------------------------------------
    //  2: Check the source
    // -------------------------------------------------------------------------
    // Need the item at this point.
    object oItem = PRCGetSpellCastItem();
    if ( GetBaseItemType(oItem) != BASE_ITEM_SPELLSCROLL )
        // Spell not cast from a scroll; no UMD check needed.
        return TRUE;

    // -------------------------------------------------------------------------
    //  3: Check use limitations (includes minimum casting ability, if desired).
    // -------------------------------------------------------------------------
    // Need remaining variables at this point.
    object oUser = OBJECT_SELF;
    int nInnateLevel = StringToInt(Get2DAString("des_crft_spells", "Level", PRCGetSpellId()));
    // Note from BioWare:
    // des_crft_spells.2da Innate Level column is used here, not (as would be
    // correct) the IPPR_Spells.2da InnateLvl column, because some of the
    // scrolls in the game (i.e. light) would not be useable (DC 30+)
    if ( CheckClassAndAbilityMatch(oUser, oItem, nInnateLevel) )
        // Scroll has no class limitations, or oUser matches those limitations.
        return TRUE;

    // -------------------------------------------------------------------------
    //  4: Having UMD is a pre-requisite
    // -------------------------------------------------------------------------
    // If we get to this point, that means oUser was allowed to use the scroll
    // by the engine, but did not pass our class/ability match. Therefore,
    // if oUser lacks UMD, then oUser's primary casting abililty is too low.
    if ( !GetHasSkill(SKILL_USE_MAGIC_DEVICE, oUser) )
    {
        // Inform the player.
        SendMessageToPC(oUser, "You lack the prerequisite ability score for casting that spell.");
        effect ePuff = EffectVisualEffect(VFX_IMP_MAGIC_RESISTANCE_USE);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, ePuff, oUser);
        return FALSE;
    }

    // -------------------------------------------------------------------------
    //  5: Check the skill
    // -------------------------------------------------------------------------
    // Base DC for casting a spell from a scroll was 25 + SpellLevel.
    // WoG uses 5 + 3 * SpellLevel.
    // We do not have a way to check for misshaps here because GetIsSkillSuccessful
    // does not return the required information
    if ( !GetIsSkillSuccessful(oUser, SKILL_USE_MAGIC_DEVICE, (5 + 3*nInnateLevel)) )
    {
        effect ePuff = EffectVisualEffect(VFX_IMP_MAGIC_RESISTANCE_USE);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, ePuff, oUser);
        return FALSE;
    }

    return TRUE;
}


void main()
{
    //--------------------------------------------------------------------------
    // Reset
    //--------------------------------------------------------------------------
    if (GetLocalInt(GetModule(),"X2_L_STOP_EXPERTISE_ABUSE") == TRUE)
    {
         SetActionMode(OBJECT_SELF,ACTION_MODE_EXPERTISE,FALSE);
         SetActionMode(OBJECT_SELF,ACTION_MODE_IMPROVED_EXPERTISE,FALSE);
    }

    //--------------------------------------------------------------------------
    // Do use magic device check
    //--------------------------------------------------------------------------
    int nRet = X2_UMD();
    SetExecutedScriptReturnValue (nRet);
}
