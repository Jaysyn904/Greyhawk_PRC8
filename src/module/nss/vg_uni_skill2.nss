////////////////////////////////////////////////////////////////////////////////
// Secondary version of the replacement for Vuldrick's Universal Skill Checker.
// Similar to vg_uni_skill, but with different local variables.
// See vg_uni_skill for important comments, such as when you do not need to
// use this script.
////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////
// This script allows a second fully-customized in-conversation skill check
// with only one additional script. As with vg_uni_skill, this is accomplished
// by setting local variables on the NPC speaker, but this script uses different
// variables. Specifically, this script uses "Skill2", "SkillDC2", "AutoDC2",
// and "SkillLimit2". The values to which these get set correspond to those for
// vg_uni_skill.
////////////////////////////////////////////////////////////////////////////////
// If you need a third version of this script, just save this under a new name,
// then replace almost every '2' with a '3'. (The one exception being the '2'
// in 'd20()'.) Update this comment and save.
////////////////////////////////////////////////////////////////////////////////


#include "nw_i0_plot"


int StartingConditional()
{
    object oSkillUser = GetPCSpeaker();
    int bSuccess = FALSE;

    // Get the settings stored as local variables.
    int nSkill = GetLocalInt(OBJECT_SELF, "Skill2");
    int nDC = GetLocalInt(OBJECT_SELF, "SkillDC2");
    int nAutoDC = GetLocalInt(OBJECT_SELF, "AutoDC2");
    int nMaxTries = GetLocalInt(OBJECT_SELF, "SkillLimit2");
    int nPrevTries = GetLocalInt(OBJECT_SELF, "Skill2AttemptsBy_" + ObjectToString(oSkillUser));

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
            SetLocalInt(OBJECT_SELF, "Skill2AttemptsBy_" + ObjectToString(oSkillUser), -nPrevTries - 1 );
        else
            SetLocalInt(OBJECT_SELF, "Skill2AttemptsBy_" + ObjectToString(oSkillUser), nPrevTries + 1 );
    }

    // Done
    return bSuccess;
}

