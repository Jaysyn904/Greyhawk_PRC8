///////////////////////////////////////////////////////////////////////////////
// deity_onlevel.nss
//
// Created by: The Krit
// Date: 11/06/06
///////////////////////////////////////////////////////////////////////////////
//
// This file is probably not something you want to change. It implements the
// checks that a PC has not violated pantheon rules when leveling.
//
///////////////////////////////////////////////////////////////////////////////
//
// To use, call CheckDeityRestrictions() in your module's OnLevelUp event.
// (The parameter should be the object leveling up, either GetPCLevellingUp()
// or a variable that has been assigned that value.)
//
// A TRUE return value indicates that the PC leveled ok.
//
// A FALSE return value indicates that the PC violated a rule and should be
// dealt with. (A message will have been sent to the PC explaining why the
// levelup was bad, but no actual de-leveling takes place in this file.)
//
// If all levelup checks are passed, call DeityRestrictionsPostLevel() to
// prepare for the next levelup. If you want to use the deity favored weapons,
// also call DeityWeaponsPostLevel().


#include "deity_include"
#include "prc_class_const"

///////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////
// FUNCTION PROTOTYPES:
///////////////////////////////////////////////////////////////////////////////

// Returns FALSE if oPC just gained a cleric level, but does not meet the
// deity's requirements.
// Returns TRUE otherwise.
// "Just gained" means since character creation, since the last call to
// DeityRestrictionsPostLevel(), or since the last server reset, whichever
// was most recent.
int CheckDeityRestrictions(object oPC);

// Call after CheckDeityRestrictions() to record the current level as accepted.
void DeityRestrictionsPostLevel(object oPC);


///////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////
// FUNCTION DEFINITIONS:
///////////////////////////////////////////////////////////////////////////////


///////////////////////////////////////////////////////////////////////////////
// CheckDeityRestrictions()
//
// Returns FALSE if oPC just gained a cleric level, but does not meet the
// deity's requirements.
//
// Returns TRUE otherwise.
//
// "Just gained" means since character creation, since the last call to
// DeityRestrictionsPostLevel(), or since the last server reset, whichever
// was most recent.
//
int CheckDeityRestrictions(object oPC)
{
    int nOldClericLevel = GetLocalInt(oPC, "ClericLevel");          // Old cleric level.
    int nNewClericLevel = (GetLevelByClass(CLASS_TYPE_CLERIC, oPC) + GetLevelByClass(CLASS_TYPE_FAVOURED_SOUL, oPC));  // New cleric level.
    string sRejectMessage = "";

    // Check if a cleric level was added.
    if ( nNewClericLevel > nOldClericLevel )
    {
        string sDeity = GetDeity(oPC);
        int nDeity = GetDeityIndex(oPC);

        // Check for an invalid deity.
        if ( nDeity < 0 )
            sRejectMessage = "The gods of this Oerth will not allow a cleric of a god from another realm!";

        // Check for an invalid alignment.
        else if ( !CheckClericAlignment(oPC, nDeity) )
        {
            if ( nOldClericLevel == 0 )
                sRejectMessage = sDeity + " does not accept those of your moral caliber!";
            else
                sRejectMessage = "You have fallen from the grace of " + sDeity + "!";
        }

        // Check for an invalid race.
        else if ( !CheckClericRace(oPC, nDeity) )
            sRejectMessage = sDeity + " does not accept those of your race!";

        // Special gender check for Lolth.
        else if ( sDeity == "Lolth"  &&  GetGender(oPC) != GENDER_FEMALE )
            // Tell the player why this is rejected.
            sRejectMessage = "Filthy male! Lolth only accepts female clerics!";

        // Check for an invalid domain.
        else if ( !CheckClericDomains(oPC, nDeity) )
            // Tell the player why this is rejected.
            sRejectMessage = "You have not chosen domains pleasing to " + sDeity + "!";

        // Check for domain/alignment conflicts.
        // (This must be last due to the if-else logic.)
        else if ( bForceAlignmentDomainMatch )
        {
            if ( GetHasFeat(DOMAIN_CHAOS, oPC)  &&  GetAlignmentLawChaos(oPC) != ALIGNMENT_CHAOTIC )
                sRejectMessage = "A cleric of chaos must be chaotic.";
            if ( GetHasFeat(DOMAIN_EVIL, oPC)  &&  GetAlignmentGoodEvil(oPC) != ALIGNMENT_EVIL )
                sRejectMessage = "A cleric of evil must be evil.";
            if ( GetHasFeat(DOMAIN_GOOD, oPC)  &&  GetAlignmentGoodEvil(oPC) != ALIGNMENT_GOOD )
                sRejectMessage = "A cleric of good must be good.";
            if ( GetHasFeat(DOMAIN_LAW, oPC)  &&  GetAlignmentLawChaos(oPC) != ALIGNMENT_LAWFUL )
                sRejectMessage = "A cleric of law must be lawful.";
        }
    }//if (cleric level added)

    // All rejections set the message.
    if ( sRejectMessage != "" )
    {
        FloatingTextStringOnCreature(sRejectMessage, oPC, FALSE);
        return FALSE;
    }

    // Passed the checks.
    return TRUE;
}


///////////////////////////////////////////////////////////////////////////////
// DeityRestrictionsPostLevel()
//
// Call after CheckDeityRestrictions() to record the current level as accepted.
//
void DeityRestrictionsPostLevel(object oPC)
{
    SetLocalInt(oPC, "ClericLevel", (GetLevelByClass(CLASS_TYPE_CLERIC, oPC) + GetLevelByClass(CLASS_TYPE_FAVOURED_SOUL, oPC)));
}

//:: void main () {}