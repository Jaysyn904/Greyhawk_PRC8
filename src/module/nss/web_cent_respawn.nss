// custom respawn for the centaur alternate world: no escape by dying

#include "nw_i0_plot"
#include "_mod_include"
#include "wog_speed_inc"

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

    // apply standard respawn: 1 hp and remove/restore effects
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectResurrection(), pc);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectHeal(1), pc);
    RemoveEffects(pc);
    RemoveBootEffect(pc, FALSE);
    ApplyBootEffect(pc, FALSE);

    // small XP penalty
    ApplyPenalty(pc);
}

