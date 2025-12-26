//  ----------------------------------------------------------------------------
//  ee_zugg_death
//  ----------------------------------------------------------------------------
/*
    OnDeath event script for Zuggtmoy (ToEE)
*/


#include "x0_i0_partywide"
//#include "hc_inc"
#include "hc_inc_exp"
#include "tk_utils"
#include "ee_zugg_inc"


// Handles the HCR XP award for killing a creature on WoG.
void AwardXP(object oKiller);


//  ----------------------------------------------------------------------------
//  MAIN
//  ----------------------------------------------------------------------------
void main()
{
    object oSelf = OBJECT_SELF;
    object oKiller = GetLastKiller();
    object oDelayer = GetModule();


    // Prevent double-firings. (HCR seemed to think this was necessary.)
    if ( GetLocalInt(oSelf, "DEAD") )
        return;
    SetLocalInt(oSelf, "DEAD", TRUE);

    // Award XP.
    AwardXP(oKiller);

    // Find the PC responsible for our death.
    while ( GetMaster(oKiller) != OBJECT_INVALID )
        oKiller = GetMaster(oKiller);

    // A little feedback for players.
    AssignCommand(oDelayer, DelayCommand(1.0, FloatingTextStringOnCreature(
        "The evil of the temple has been destroyed!", oKiller, TRUE)));

    // Prevent a repeat of the end sequence (run by the death orb, presumably).
    if ( !GetLocalInt(oSelf, LV_END_SEQUENCE) )
    {
        SetLocalInt(oSelf, LV_END_SEQUENCE, TRUE);
        // A little extra experience for ending the quest.
        // Delayed so that it occurs in the combat log after the stuff more
        // directly related to Zuggs' death.
        AssignCommand(oDelayer, DelayCommand(1.5, GiveXPToAll(oKiller, 1000)));
        // Find someplace safer to be.
        AssignCommand(oDelayer, DelayCommand(2.0, EscapeFromToEE(oKiller, oSelf)));
        // Might as well remove the no-longer needed Death Orb and elemental gems.
        DestroyObject(GetItemPossessedByParty(oKiller, "EE_DeathOrb"), 9.0);
        DestroyObject(GetItemPossessedByParty(oKiller, "EE_Gem_Elemental_Air"),   9.0);
        DestroyObject(GetItemPossessedByParty(oKiller, "EE_Gem_Elemental_Earth"), 9.0);
        DestroyObject(GetItemPossessedByParty(oKiller, "EE_Gem_Elemental_Fire"),  9.0);
        DestroyObject(GetItemPossessedByParty(oKiller, "EE_Gem_Elemental_Water"), 9.0);
        //DestroyObject(GetItemPossessedByParty(oKiller, "EE_Gem_Elemental_Titanium"), 9.0);
        // Sorry. "Not my fault everyone else limits themselves to four elements." :)
    }
}


// -----------------------------------------------------------------------------
// Handles the HCR XP award for killing a creature on WoG.
// (Trimmed down version of what is in the HCR death script, plus multi-henchman
// support. Wackiness left intact.)
void AwardXP(object oKiller)
{
    object oSelf = OBJECT_SELF;
    object oMyArea = GetArea(OBJECT_SELF);

    // Quick abort for DMs and self.
    if ( oKiller == oSelf  ||  GetIsDM(oKiller) )
        return;


    // Calculate the party size.
    int nPartyMembers = 0;
    int nHenchmen = 0;
    int nPartyLevelSum = 0;
    int nHighLevel = 0;
    int nHitDice;
    // Loop through PCs in the party.
    object oPC = GetFirstFactionMember(oKiller);
    while ( oPC != OBJECT_INVALID )
    {
        // Do not count DMs.
        if ( !GetIsDM(oPC) )
        {
            // Advance the party count.
            nPartyMembers++;

            // Check for henchmen.
            int nHench = 1;
            object oHench = GetHenchman(oPC, 1);
            while ( oHench != OBJECT_INVALID )
            {
                // Count this henchman.
                nHenchmen++;
                nPartyMembers++;
                // Add in the hit dice.
                nHitDice = GetHitDice(oHench);
                nPartyLevelSum += nHitDice;
                // This could be the highest level in the party.
                if ( nHitDice > nHighLevel )
                    nHighLevel = nHitDice;
                // Update the loop.
                oHench = GetHenchman(oHench, ++nHench);
            }

            // Add in the hit dice.
            nHitDice = GetHitDice(oPC);
            // Adjust levels if they are more than 4 apart.
            // (This is a bit borked in that it depends on the order in which
            // creatures are processed, but whatever. Not fixing HCR today. --TK)
            if ( nHighLevel - nHitDice > 4 )
                nPartyLevelSum += nHighLevel;
            else
                nPartyLevelSum += nHitDice;
            // This could be the highest level in the party.
            if ( nHitDice > nHighLevel )
                nHighLevel = nHitDice;
        }//if not a DM

        // Update the loop.
        oPC = GetNextFactionMember(oKiller);
    }

    // If no PCs were found, exit out.
    if ( nPartyMembers == 0 )
        return;

    // Compute XP based on average party level and monster CR using the XP table.
    // Note: Bonus XP is added AFTER the XP is computed from the table.
    object oMod    = GetModule();
    int nBaseExp   = GetLocalInt(oMod, "BASEXP");
    int nBonusExp  = GetLocalInt(oMod, "BONUSXP");
    float fCR      = GetChallengeRating(OBJECT_SELF);
    int nCR        = (fCR < 1.0) ? 1 : FloatToInt(fCR);
    float fPLAvg   = IntToFloat(nPartyLevelSum) / IntToFloat(nPartyMembers);

    int nCharXP    = (UseXPTable(nBaseExp, fCR, FloatToInt(fPLAvg)) + nBonusExp)
                     / nPartyMembers;
    // If CR is less than 1, multiply XP by CR.
    if ( fCR < 1.0 )
        nCharXP = FloatToInt(nCharXP * fCR);
    // HCR - Fix for henchmen getting only 3/4 xp for kills rest goes to party.
    if ( nHenchmen > 0 )
        nCharXP += (nCharXP*nHenchmen/8) / (nPartyMembers - nHenchmen);


    // Loop through the faction again, this time to give out the adjusted XP.
    oPC = GetFirstFactionMember(oKiller);
    while ( oPC != OBJECT_INVALID )
    {
        if ( !GetIsDM(oPC)  &&  oMyArea == GetArea(oPC) )
        {
            // Discourages grouping of higher levels with lower levels to get XP.
            int nSCharXP = (UseXPTable(nBaseExp, fCR, GetHitDice(oPC)) + nBonusExp)
                           / nPartyMembers;
            // If CR is less than 1, multiply XP by CR.
            if ( fCR < 1.0 )
                nSCharXP = FloatToInt(nSCharXP * fCR);
            // Fix for henchmen getting only 3/4 xp for kills rest goes to party.
            if ( nHenchmen > 0 )
                nSCharXP += (nSCharXP*nHenchmen/8) / (nPartyMembers - nHenchmen);

            // Party XP should never be more than single-character XP.
            // (This is a bit borked in that it depends on the order in which
            // creatures are processed, but whatever. Not fixing HCR today. --TK)
            if ( nCharXP > nSCharXP  &&  nPartyMembers > 1 )
                nCharXP = nSCharXP;

            // Should never get XP if 8+ CR levels above CR.
            // (Huh? Double-counting nCR? Whatever. Not fixing HCR today. --TK)
            if ( GetHitDice(oPC) - nCR >= 8 + nCR )
                nCharXP = 0;

            // The actual award:
            if ( nCharXP > 0 )
                GiveXPToCreature(oPC, nCharXP);
            else if ( nPartyMembers == 1 )
                SendMessageToPC(oPC, "You learn nothing from this kill, you are too far advanced in level");
            else
                SendMessageToPC(oPC, "You learn nothing from this kill, your party is too far advanced in level");
        }
        // Update the loop.
        oPC = GetNextFactionMember(oKiller);
    }
}
