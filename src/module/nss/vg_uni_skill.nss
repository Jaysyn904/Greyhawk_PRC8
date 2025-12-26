////////////////////////////////////////////////////////////////////////////////
// Formerly Vuldrick's Universal Skill Checker
// However, that script did nothing but a DC 10 disable trap check (possibly
// untrained), so it got scrapped. (Yes, regardless of what local variables were
// set, the skill check was always for disable traps and the DC was always 10.)
////////////////////////////////////////////////////////////////////////////////
// For skill checks, remember that you have several standard scripts available:
//   x0_d2_sk* -- provide easy, medium, and hard checks for heal, hide, listen,
//                lore, move silently, open lock, parry, perform, persuade,
//                pick pocket, search, set trap, spellcraft, spot, taunt,
//   x2_appraise_* -- provide easy, medium, and hard appraise checks.
//   x2_bluff_* -- provide easy, medium, and hard bluff checks.
//   x2_intimdt_* -- provide easy, medium, and hard intimidate checks.
// That covers the three main in-conversation skills (persuade, bluff, and
// intimidate), so should give you a lot of mileage without using this script.
////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////
// This script allows full customized in-conversation skill checks with only
// one script. This is accomplished by setting local variables on the NPC
// speaker, namely "Skill" with the integer index of the skill and "SkillDC"
// with the integer value of the DC of the check. If you prefer to use an
// 'auto-DC', do not set "SkillDC", but instead set "AutoDC".
//
// See also vg_uni_skill2 if a second in-conversation skill check is needed and
// is not covered by the standard scripts.
//
// The values to set "Skill" to are the standard skill indices, listed here
// for reference:
/*
        Animal empathy   == 0
        Appraise         == 20
        Bluff            == 23
        Concentration    == 1
        Craft armor      == 25
        Craft trap       == 22
        Craft weapon     == 26
        Disable trap     == 2
        Discipline       == 3
        Heal             == 4
        Hide             == 5
        Intimidate       == 24
        Listen           == 6
        Lore             == 7
        Move silently    == 8
        Open lock        == 9
        Parry            == 10
        Perform          == 11
        Persuade         == 12
        Pick pocket      == 13
        Ride             == 27
        Search           == 14
        Set trap         == 15
        Spellcraft       == 16
        Spot             == 17
        Taunt            == 18
        Tumble           == 21
        Use magic device == 19
*/
// The accepted values for "AutoDC" are the following:
// (in order of increasing difficulty; only used if "SkillDC" is not set)
/*
        Easy      == 0;
        Medium    == 1;
        Hard      == 2;
        Superior  == 3;
        Master    == 4;
        Legendary == 5;
        Epic      == 6;
*/
// You can also set a local integer named "SkillLimit" to the number of times a
// particular PC is allowed to attempt this check. For example, if it is set to
// 1, then if a PC fails the first check, then no further checks will succeed.
// Thought this might be a fun thing to have available. (It's not part of
// Vuldrick's system.) -- TK.
////////////////////////////////////////////////////////////////////////////////


#include "nw_i0_plot"


int StartingConditional()
{
    object oSkillUser = GetPCSpeaker();
    int bSuccess = FALSE;

    // Get the settings stored as local variables.
    int nSkill = GetLocalInt(OBJECT_SELF, "Skill");
    int nDC = GetLocalInt(OBJECT_SELF, "SkillDC");
    int nAutoDC = GetLocalInt(OBJECT_SELF, "AutoDC");
    int nMaxTries = GetLocalInt(OBJECT_SELF, "SkillLimit");
    int nPrevTries = GetLocalInt(OBJECT_SELF, "SkillAttemptsBy_" + ObjectToString(oSkillUser));

    // See if we are limiting attempts.
    if ( nMaxTries != 0 )
    {
        if ( nPrevTries < 0 )
            // We succeeded before, so no need to roll again.
            return TRUE;
        if ( nPrevTries >= nMaxTries )
            // We tried as often as allowed. Success is no longer an option.
            return FALSE;
    }

    // Make sure the PC has the skill in question.
    if ( !GetHasSkill(nSkill, oSkillUser) )
        return FALSE;

    // Determine whether to use a fixed or auto DC.
    if ( nDC != 0 )
        // Fixed DC
        bSuccess = GetSkillRank(nSkill, oSkillUser) + d20() >= nDC;
    else
        // Auto-DC
        bSuccess = AutoDC(nAutoDC, nSkill, oSkillUser);

    // See if we are limiting attempts.
    if ( nMaxTries != 0 )
    {
        // Record this attempt.
        if ( bSuccess )
            SetLocalInt(OBJECT_SELF, "SkillAttemptsBy_" + ObjectToString(oSkillUser), -nPrevTries - 1 );
        else
            SetLocalInt(OBJECT_SELF, "SkillAttemptsBy_" + ObjectToString(oSkillUser), nPrevTries + 1 );
    }

    // Done
    return bSuccess;
}

