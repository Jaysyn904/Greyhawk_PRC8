// This is the module-wide spell hook for World of Greyhawk.
// Currently it just allows an area-specific hook to run.
//
// Note that there are two other hooks run by each spell. The order of hooks is:
// 1) x2_pc_umdcheck -- Checks UMD failure on scrolls.
// 2) module-specified spellhook (this script)
// 3) x2_pc_craft -- Handles scribe scroll et al.

// Area-specific hooks follow the same rules as module-wide hooks, but are
// only run when a spell is cast in that area. So the hook is run by the caster,
// and in order to cancel a spell, the hook must make a call to
// SetModuleOverrideSpellScriptFinished(), which requires including
// x2_inc_switches.


// The name of the local string that contains an area's spellhook script name.
const string AREA_HOOK_LV = "SPELLHOOK_SCRIPT";


void main()
{
    // Look for an area-specific hook to run.
    object oArea = GetArea(OBJECT_SELF);
    ExecuteScript(GetLocalString(oArea, AREA_HOOK_LV), OBJECT_SELF);
}

