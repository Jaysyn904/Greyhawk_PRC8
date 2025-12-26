//::///////////////////////////////////////////////
//::Rod of Fast Buffing Item Event Script
/*
    This is the event script for the rod of fast
    buffing. This rod allows casters to group
    all their buffing spells into a single action

    Original at http://nwvault.ign.com/View.php?view=Prefabs.Detail&id=718
    Modified slightly to preserve metamagic used
    when spell was cast into rod.
*/
//:://////////////////////////////////////////////

#include "x2_inc_switches"
#include "prc_inc_spells"

//showing spell names is a 2da file hit. When storing
//a lot of spells this can cause a significant delay
//When this value is false it will just show spell
//ID numbers.
const int knShowSpellName = TRUE;

// Update the Rod's description to show the currently assigned
// spells whenever a new spell is added or the Rod is cleared.
const int UPDATE_DESCRIPTION = TRUE;

//used to store the number of spells on the rod
const string ksNumSpells = "NumSpells";
//used as a base to store a spell ID to cast
const string ksCastSpellId = "CastSpells";
//stores the spell name when you assign a spell.
const string ksCastSpellName = "SpellName";
//stores the metamagic when you assign a spell.
const string ksCastSpellMeta = "MetaMagic";
//stores the caster class when you assign a spell.
const string ksCastSpellClass = "CasterClass";

//clears out the spells from the Rod
void ClearRodSpells(object oItem);

//returns true if oTarget is a member of the oPC's party
int GetIsPartyMember(object oPC, object oTarget);

// Returns a string representing the metamagic feat corresponding to the given nMeta,
// which should be PRCGetMetaMagicFeat(). Returns an empty string for METAMAGIC_ANY and
// METAMAGIC_NONE.
// string GetMetaMagicString(int nMeta);

// Modify the description of the rod to be the default description plus a list of
// the assigned spells.
void ModifyDescription(object oItem);

// Try to determine the spell level for spells gained via cleric domains.
int GetClericDomainLevel(int nSpellID, object oPC);

void main()
{
    int nEvent = GetUserDefinedItemEventNumber();

    object oPC;         //The caster
    object oItem;       //This item
    object oTarget;      //Target of Rod Use

    int nSpellId;       //Used to hold the ID of the current spell;
    int nSpellMeta = METAMAGIC_ANY;     //Used to hold the metamagic of the current spell;
    int nSpellClass;    // The class the spell was cast from (used for domain spells)
    int nNumOfSpells;   //Used to hold the current number of spells on the rod

    string strItemName; // The name of this item (e.g. "Extended Rod of Fast Buffing")
    string strSpellName;//Used to hold the Spell Name
    string strSpellMeta;//Used to hold the Spell's metamagic description

    int nResult = X2_EXECUTE_SCRIPT_CONTINUE;

    //this handles "use" or activation of item.
    if (nEvent ==  X2_ITEM_EVENT_ACTIVATE)
    {
        nResult = X2_EXECUTE_SCRIPT_END;
        oItem = GetItemActivated();
        strItemName = GetName(oItem);
        nNumOfSpells = GetLocalInt(oItem, ksNumSpells);
        oPC = GetItemActivator();
        oTarget = GetItemActivatedTarget();

        //Disable use in combat
        if(GetIsInCombat(oPC))
        {
            FloatingTextStringOnCreature("Can't use rod in combat", oPC, FALSE);
            SetExecutedScriptReturnValue(nResult);
            return;
        }

        // Are any spells assigned yet?
        if(nNumOfSpells<1)
        {
            SendMessageToPC(oPC, "No spells assigned on " + strItemName);
            SetExecutedScriptReturnValue(nResult);
            return;
        }

        //check if the rod is targeting itself and clear out spells if it is
        if(oItem == oTarget)
        {
            SendMessageToPC(oPC, "Clearing assigned spells from " + strItemName);
            ClearRodSpells(oItem);
            if (UPDATE_DESCRIPTION)  {
                ModifyDescription(oItem);
                }
            SetExecutedScriptReturnValue(nResult);
            return;
        }

        if(!GetIsObjectValid(oTarget)
            || !GetIsPartyMember(oPC, oTarget))
        {
            SendMessageToPC(oPC, "The target is invalid.");
            SendMessageToPC(oPC, strItemName + " has the following spells assigned:");
            int n;
            for(n = 1; n <= nNumOfSpells; n++)
                {
                //Get the name of the spell stored at location n
                strSpellName = GetLocalString(oItem, ksCastSpellName + IntToString(n));

                //Get the metamagic of the spell stored at location n
                nSpellMeta = GetLocalInt(oItem, ksCastSpellMeta + IntToString(n));
                if ( nSpellMeta>0 && nSpellMeta<255 )
                    strSpellMeta = " (" + GetMetaMagicString(nSpellMeta) + ")";
                else
                    strSpellMeta = "";
                SendMessageToPC(oPC, "  position " + IntToString(n) + ": " + strSpellName + strSpellMeta);
                }
            SetExecutedScriptReturnValue(nResult);
            return;
        }

        SendMessageToPC(oPC, " Attempting to fast cast " + IntToString(nNumOfSpells) + " spells.");

        // Note that the talk table entries for spell failure are 83317 for generic ("Spell Failure")
        // and 52946 for arcane ("Spell failed due to arcane spell failure!"). Also, voice chat constant
        // VOICE_CHAT_SPELLFAILED may be used with PlayVoiceChat.

        //iterate through array of spells and store casting action
        int n, nHasSpell, nDomainLevel;
        string sDomain;
        for(n = 1; n <= nNumOfSpells; n++)
        {
            //get spell id stored at location n
            nSpellId = GetLocalInt(oItem, ksCastSpellId + IntToString(n));

            //Get the name of the spell stored at location n
            strSpellName = GetLocalString(oItem, ksCastSpellName + IntToString(n));

            //Get the caster class of the spell stored at location n
            nSpellClass = GetLocalInt(oItem, ksCastSpellClass + IntToString(n));

            //Get the metamagic of the spell stored at location n
            nSpellMeta = GetLocalInt(oItem, ksCastSpellMeta + IntToString(n));
            if ( nSpellMeta>0 && nSpellMeta<255 )
                strSpellMeta = " (" + GetMetaMagicString(nSpellMeta) + ")";
            else
                strSpellMeta = "";
            nHasSpell = GetHasSpell(nSpellId, oPC);
            if(0 != nSpellId //if there was a valid spell id assigned
               && 1 <= nHasSpell) //and the caster has access to the spell
            {
                if ( nSpellClass == CLASS_TYPE_CLERIC )
                {
                    nDomainLevel = GetClericDomainLevel(nSpellId, oPC);
                    if (nDomainLevel > 0)
                        {
                        sDomain = " (domain)";
                        }
                    else
                        {
                        sDomain = "";
                        }
                }
                else
                {
                    nDomainLevel = 0;
                    sDomain = "";
                }
                // Store cast action. Setting cheatcasting to false causes the
                // caster to cast the spell himself using the appropriate slot.
                AssignCommand(oPC,
                ActionCastSpellAtObject(nSpellId
                                        , oTarget
                                        , nSpellMeta
                                        , FALSE
                                        , nDomainLevel
                                        , PROJECTILE_PATH_TYPE_DEFAULT
                                        , TRUE));
                SendMessageToPC(oPC, "Casting spell "
                                + strSpellName
                                + sDomain
                                + strSpellMeta
                                + " from postion "
                                + IntToString(n)
                                + " on "
                                + strItemName);
				// Spells cast simultaneously will have same metamagic. Add slight delay to avoid that ...
                if ( n < nNumOfSpells )
                    AssignCommand(oPC, ActionWait(0.1));
            }
            else {
                SendMessageToPC(oPC, "Unable to cast spell "
                                + strSpellName
                                + strSpellMeta
                                + " from postion "
                                + IntToString(n)
                                + " on "
                                + strItemName);
                }
        }
    } //This Event Handles assigning the spells
    else if (nEvent ==  X2_ITEM_EVENT_SPELLCAST_AT)
    {
        oItem = PRCGetSpellTargetObject();
        strItemName = GetName(oItem);
        nSpellId = PRCGetSpellId();
        nSpellMeta = PRCGetMetaMagicFeat();
        nSpellClass = GetLastSpellCastClass();
        // To keep behavior of older version when no metamagic is used
        if ( nSpellMeta==METAMAGIC_NONE )
            nSpellMeta = METAMAGIC_ANY;
        oPC = OBJECT_SELF;
        nNumOfSpells = GetLocalInt(oItem, ksNumSpells) + 1;

        SetLocalInt(oItem, ksNumSpells , nNumOfSpells);
        SetLocalInt(oItem, ksCastSpellId + IntToString(nNumOfSpells), nSpellId);
        // store the metamagic of the spell at location n
        SetLocalInt(oItem, ksCastSpellMeta + IntToString(nNumOfSpells), nSpellMeta);
        // store the metamagic of the spell at location n
        SetLocalInt(oItem, ksCastSpellClass + IntToString(nNumOfSpells), nSpellClass);

        strSpellName = (knShowSpellName)
                        ? Get2DAString("spells", "Label", nSpellId)
                        : IntToString(nSpellId);

        if ( nSpellMeta>0 && nSpellMeta<255 )
            strSpellMeta = " (" + GetMetaMagicString(nSpellMeta) + ")";
        else
            strSpellMeta = "";

        SetLocalString(oItem, ksCastSpellName + IntToString(nNumOfSpells), strSpellName);

        SendMessageToPC(oPC, "Assigning "
                          + strSpellName
                          + strSpellMeta
                          + " at postion "
                          + IntToString(nNumOfSpells)
                          + " on "
                          + strItemName);

        if (UPDATE_DESCRIPTION)  {
            ModifyDescription(oItem);
            }

        nResult = X2_EXECUTE_SCRIPT_END;
    }

    //Pass the return value back to the calling script
    SetExecutedScriptReturnValue(nResult);
}


//returns true if oTarget is a member of the oPC's party
int GetIsPartyMember(object oPC, object oTarget)
{
    if(oPC == oTarget) return TRUE;

    int nPartyMember = FALSE;
    object oPartyMember = GetFirstFactionMember(oPC, FALSE);
    while(GetIsObjectValid(oPartyMember) == TRUE)
    {
        if(oPartyMember == oTarget)
        {
            nPartyMember = TRUE;
            break;
        }
        oPartyMember = GetNextFactionMember(oPC, FALSE);
    }

    return nPartyMember;
}

//clears out the spells from the Rod
void ClearRodSpells(object oItem)
{
   //get number of spells assigned
    int nNumOfSpells = GetLocalInt(oItem, ksNumSpells);

    //iterate through array of spells and delete the local variable
    int n;
    for(n = 1; n <= nNumOfSpells; n++)
    {
        //Delete spell id stored at location n
        DeleteLocalInt(oItem, ksCastSpellId + IntToString(n));

        //Delete spell metamagic stored at location n
        DeleteLocalInt(oItem, ksCastSpellMeta + IntToString(n));

        //Delete the caster class of the spell stored at location n
        DeleteLocalInt(oItem, ksCastSpellClass + IntToString(n));

        //Delete the name of the spell stored at location n
        DeleteLocalString(oItem, ksCastSpellName + IntToString(n));
    }
    DeleteLocalInt(oItem, ksNumSpells);
}

// Returns a string representing the metamagic feat corresponding to the given nMeta,
// which should be PRCGetMetaMagicFeat(). Returns an empty string for METAMAGIC_ANY and
// METAMAGIC_NONE.
/* string GetMetaMagicString(int nMeta)
    {
    if ( nMeta & METAMAGIC_EMPOWER )
        return "empowered";
    else if ( nMeta & METAMAGIC_EXTEND )
        return "extended";
    else if ( nMeta & METAMAGIC_MAXIMIZE )
        return "maximized";
    else if ( nMeta & METAMAGIC_QUICKEN )
        return "quickened";
    else if ( nMeta & METAMAGIC_SILENT )
        return "silenced";
    else if ( nMeta & METAMAGIC_STILL )
        return "stilled";
    return "";
    }
 */
// Modify the description of the rod to be the default description plus a list of the assigned spells.
void ModifyDescription(object oItem)
    {
    int nNumOfSpells = GetLocalInt(oItem, ksNumSpells);
    string sOrigDesc = GetDescription(oItem, TRUE, TRUE);
    string sNewDesc;
    if ( nNumOfSpells > 0 )
        {
        int n;
        int nSpellMeta;
        string strSpellName;
        string strSpellMeta;
        sNewDesc = sOrigDesc + "\n\n<cþ>Currently assigned spells:";
        for(n = 1; n <= nNumOfSpells; n++)
            {
            //Get the name of the spell stored at location n
            strSpellName = GetLocalString(oItem, ksCastSpellName + IntToString(n));

            //Get the metamagic of the spell stored at location n
            nSpellMeta = GetLocalInt(oItem, ksCastSpellMeta + IntToString(n));
            if ( nSpellMeta>0 && nSpellMeta<255 )
                strSpellMeta = " (" + GetMetaMagicString(nSpellMeta) + ")";
            else
                strSpellMeta = "";
            sNewDesc = sNewDesc + "\n  position " + IntToString(n) + ": " + strSpellName + strSpellMeta;
            }
        sNewDesc = sNewDesc + "</c>";
        }
    else
        {
        sNewDesc = sOrigDesc + "\n\n<cþ>No spells currently assigned.</c>";
        }
    SetDescription(oItem, sNewDesc, TRUE);
    }

// Determine if a creature has a given domain. The domain is one of
// the FEAT_*_DOMAIN_POWER constants.
// We need this instead of just GetHasDomain because the latter returns
// false if the domain has a power with limited uses and it has already been
// used. There was trouble related to this with cleric leveling discussed on the
// WoG boards. We are using the trick of incrementing the remaining uses by one
// and then checking if a use is left to see if the creature had the domain at
// all, then decrementing so that the check doesn't leave the creature with extra
// uses.
int bCreatureHasFeat(int nDomain, object oCreature)
    {
    // First, just try the check. We only need the increment/decrement trick if
    // this returns false
    if ( GetHasFeat(nDomain, oCreature) )
        return TRUE;
    // If we are here, GetHasFeat returned 0, so increment, check, decrement
    IncrementRemainingFeatUses(oCreature, nDomain);
    int bHasFeat = GetHasFeat(nDomain, oCreature);
    DecrementRemainingFeatUses(oCreature, nDomain);
    return bHasFeat;
    }

// Try to determine the spell level for spells gained via cleric domains.
// *** Will need to check that the right thing happens when a spell is available both
// as a normal cleric spell and a domain spell (e.g. Divine Power, True Seeing, etc.).
int GetClericDomainLevel(int nSpellID, object oPC)
    {
    int nClericLevels = GetLevelByClass(CLASS_TYPE_CLERIC,oPC);
    if ( nClericLevels < 1 )  // only worried about clerics
        {
        return 0;
        }
    // The toon has cleric levels. For better or worse, that doesn't mean the spell was cast from the cleric spell book.
    int nDomainLevel = 0;
    int nPCDomainsChecked = 0;
    if ( nDomainLevel==0  &&  nPCDomainsChecked<2  &&  bCreatureHasFeat(FEAT_AIR_DOMAIN_POWER, oPC) )
        {
        nPCDomainsChecked++;
        // This domain adds no buffing spells to a cleric's spellbook
        }
    if ( nDomainLevel==0  &&  nPCDomainsChecked<2  &&  bCreatureHasFeat(FEAT_ANIMAL_DOMAIN_POWER, oPC) )
        {
        nPCDomainsChecked++;
        switch (nSpellID)
            {
            case SPELL_CATS_GRACE:      nDomainLevel = 2; break;
            case SPELL_TRUE_SEEING:     nDomainLevel = 3; break;
            case SPELL_POLYMORPH_SELF:  nDomainLevel = 5; break;
            }
        }
    if ( nDomainLevel==0  &&  nPCDomainsChecked<2  &&  bCreatureHasFeat(FEAT_DEATH_DOMAIN_POWER, oPC) )
        {
        nPCDomainsChecked++;
        // This domain adds no buffing spells to a cleric's spellbook
        }
    if ( nDomainLevel==0  &&  nPCDomainsChecked<2  &&  bCreatureHasFeat(FEAT_DESTRUCTION_DOMAIN_POWER, oPC) )
        {
        nPCDomainsChecked++;
        // This domain adds no buffing spells to a cleric's spellbook
        }
    if ( nDomainLevel==0  &&  nPCDomainsChecked<2  &&  bCreatureHasFeat(FEAT_EARTH_DOMAIN_POWER, oPC) )
        {
        nPCDomainsChecked++;
        switch (nSpellID)
            {
            case SPELL_STONESKIN:       nDomainLevel = 4; break;
            case SPELL_ENERGY_BUFFER:   nDomainLevel = 5; break;
            }
        }
    if ( nDomainLevel==0  &&  nPCDomainsChecked<2  &&  bCreatureHasFeat(FEAT_EVIL_DOMAIN_POWER, oPC) )
        {
        nPCDomainsChecked++;
        // This domain adds no buffing spells to a cleric's spellbook
        }
    if ( nDomainLevel==0  &&  nPCDomainsChecked<2  &&  bCreatureHasFeat(FEAT_FIRE_DOMAIN_POWER, oPC) )
        {
        nPCDomainsChecked++;
        switch (nSpellID)
            {
            case SPELL_ENERGY_BUFFER:   nDomainLevel = 5; break;
            }
        }
    if ( nDomainLevel==0  &&  nPCDomainsChecked<2  &&  bCreatureHasFeat(FEAT_GOOD_DOMAIN_POWER, oPC) )
        {
        nPCDomainsChecked++;
        switch (nSpellID)
            {
            case SPELL_STONESKIN:       nDomainLevel = 4; break;
            }
        }
    if ( nDomainLevel==0  &&  nPCDomainsChecked<2  &&  bCreatureHasFeat(FEAT_HEALING_DOMAIN_POWER, oPC) )
        {
        nPCDomainsChecked++;
        switch (nSpellID)
            {
            case SPELL_CURE_SERIOUS_WOUNDS:  nDomainLevel = 2; break;
            case SPELL_HEAL:            nDomainLevel = 5; break;
            }
        }
    if ( nDomainLevel==0  &&  nPCDomainsChecked<2  &&  bCreatureHasFeat(FEAT_KNOWLEDGE_DOMAIN_POWER, oPC) )
        {
        nPCDomainsChecked++;
        switch (nSpellID)
            {
            case SPELL_IDENTIFY:        nDomainLevel = 1; break;
            case SPELL_KNOCK:           nDomainLevel = 2; break;
            case SPELL_CLAIRAUDIENCE_AND_CLAIRVOYANCE:  nDomainLevel = 3; break;
            case SPELL_TRUE_SEEING:     nDomainLevel = 4; break;
            case SPELL_LEGEND_LORE:     nDomainLevel = 6; break;
            }
        }
    if ( nDomainLevel==0  &&  nPCDomainsChecked<2  &&  bCreatureHasFeat(FEAT_MAGIC_DOMAIN_POWER, oPC) )
        {
        nPCDomainsChecked++;
        switch (nSpellID)
            {
            case SPELL_MAGE_ARMOR:      nDomainLevel = 1; break;
            case SPELL_STONESKIN:       nDomainLevel = 4; break;
            }
        }
    if ( nDomainLevel==0  &&  nPCDomainsChecked<2  &&  bCreatureHasFeat(FEAT_PLANT_DOMAIN_POWER, oPC) )
        {
        nPCDomainsChecked++;
        switch (nSpellID)
            {
            case SPELL_BARKSKIN:       nDomainLevel = 2; break;
            }
        }
    if ( nDomainLevel==0  &&  nPCDomainsChecked<2  &&  bCreatureHasFeat(FEAT_PROTECTION_DOMAIN_POWER, oPC) )
        {
        nPCDomainsChecked++;
        switch (nSpellID)
            {
            case SPELL_MINOR_GLOBE_OF_INVULNERABILITY:  nDomainLevel = 4; break;
            case SPELL_ENERGY_BUFFER:   nDomainLevel = 5; break;
            }
        }
    if ( nDomainLevel==0  &&  nPCDomainsChecked<2  &&  bCreatureHasFeat(FEAT_STRENGTH_DOMAIN_POWER, oPC) )
        {
        nPCDomainsChecked++;
        switch (nSpellID)
            {
            case SPELL_DIVINE_POWER:    nDomainLevel = 3; break;
            case SPELL_STONESKIN:       nDomainLevel = 5; break;
            }
        }
    if ( nDomainLevel==0  &&  nPCDomainsChecked<2  &&  bCreatureHasFeat(FEAT_SUN_DOMAIN_POWER, oPC) )
        {
        nPCDomainsChecked++;
        // This domain adds no buffing spells to a cleric's spellbook
        }
    if ( nDomainLevel==0  &&  nPCDomainsChecked<2  &&  bCreatureHasFeat(FEAT_TRAVEL_DOMAIN_POWER, oPC) )
        {
        nPCDomainsChecked++;
        switch (nSpellID)
            {
            case SPELL_FREEDOM_OF_MOVEMENT:  nDomainLevel = 3; break;
            case SPELL_HASTE:           nDomainLevel = 5; break;
            }
        }
    if ( nDomainLevel==0  &&  nPCDomainsChecked<2  &&  bCreatureHasFeat(FEAT_TRICKERY_DOMAIN_POWER, oPC) )
        {
        nPCDomainsChecked++;
        switch (nSpellID)
            {
            case SPELL_INVISIBILITY:    nDomainLevel = 2; break;
            case SPELL_INVISIBILITY_SPHERE:  nDomainLevel = 3; break;
            case SPELL_IMPROVED_INVISIBILITY:  nDomainLevel = 5; break;
            }
        }
    if ( nDomainLevel==0  &&  nPCDomainsChecked<2  &&  bCreatureHasFeat(FEAT_WAR_DOMAIN_POWER, oPC) )
        {
        nPCDomainsChecked++;
        switch (nSpellID)
            {
            case SPELL_CATS_GRACE:      nDomainLevel = 2; break;
            case SPELL_AURA_OF_VITALITY:  nDomainLevel = 7; break;
            }
        }
    if ( nDomainLevel==0  &&  nPCDomainsChecked<2  &&  bCreatureHasFeat(FEAT_WATER_DOMAIN_POWER, oPC) )
        {
        nPCDomainsChecked++;
        // This domain adds no buffing spells to a cleric's spellbook
        }

    // This spell was not possibly a domain spell for this PC
    if ( nDomainLevel == 0 )
        return nDomainLevel;

    // The PC *could* be casting the spell as a cleric domain spell. Let's add a quick sanity check
    // to make sure this doesn't fail for casters who took a token cleric level for some reason.
    int nWis = GetAbilityScore(oPC, ABILITY_WISDOM, TRUE);
    if ( ( nClericLevels < nDomainLevel*2-1 ) || ( nWis < 10+nDomainLevel ) )
        nDomainLevel = 0;

    return nDomainLevel;

    }

