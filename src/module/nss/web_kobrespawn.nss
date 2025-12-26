// custom resapwn script for alternate epic kobold lands area

#include "nw_i0_plot"
#include "_mod_include"
#include "wog_speed_inc"

const string WP_TAG = "WP_web_kobtiamat";
void ApplyPenalty(object pc)
{
    int nHD = GetHitDice(pc);
    int nXP = GetXP(pc);
    int nPenalty = nHD * 20; // xp per level
    int nNewXP = nXP - nPenalty;

    int nMin = GetMinXP(nHD);
    if (nNewXP < nMin)
        nNewXP = nMin; // cannot lose level
    nPenalty = nXP - nNewXP;
    SendMessageToPC(pc, "Lost " + IntToString(nPenalty) + "xp");
    SetXP(pc, nNewXP);
}

void main()
{
    object pc = GetLastRespawnButtonPresser();

    // apply standard respawn: 100 hp and remove/restore effects
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectResurrection(), pc);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectHeal(100), pc);
    RemoveEffects(pc);
    RemoveBootEffect(pc, FALSE);

    // small XP penalty
    ApplyPenalty(pc);

    // standard respawn location and penalties
    object wp = GetWaypointByTag(WP_TAG);
    DelayCommand(0.1, AssignCommand(pc, ClearAllActions()));
    DelayCommand(0.2, AssignCommand(pc, ActionJumpToObject(wp)));
}

