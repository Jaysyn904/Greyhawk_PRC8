//=============================================================================
//  Wilderness Lore System Core Functions
//
//  Created by: LoneAvenger
//  Version: 1.0
//  Latest revision: 19/Mar/2005
//
//  Core functions and routines used by all Wilderness Lore System scripts.
//=============================================================================

#include "X0_I0_PARTYWIDE"
#include "prc_class_const"

/* FUNCTION PROTOTYPES */

// Main functions (see descriptions at the implementation section)
int WildernessTrailCheck(int nDC = 18);
int WildernessRestCheck(object oPC, int nDC = 12);
int WildernessWarningCheck(int nDC = 20);
int WildernessAreaCheck(int nDC = 20);

// Auxiliary functions
int GetIsWildernessArea(object oArea);
int GetWildernessLevels(object oPC);
int GetWildernessSynergyBonus(object oPC);
int GetWildernessRanks(object oPC, int bIsTracking = FALSE);
int GetWildernessRanksPR(object oPC, int bIsTracking = FALSE);
int GetBestWildernessRanksFromParty(object oPC);
string GetWildernessInfo(object oObject, string sMessage);
void GiveWildernessXP(object oPC, int nDC);
int GetWildernessDC(object oObject, int nDC) ;
int GetWildernessRestDC(object oArea, int nDC);
int GetWildernessDCAdj(object oPC);
int ApplyWildernessBonusToDC(int nWLRanks, int nDC);
int GetHasWildernessRequisits(object oPC);
int GetIsWildernessCheckSuccessful(object oPC, int nDC, int bShowFailure = TRUE);
int CustomGenericCheck(object oPC, string sCheckDescription, int nRanks, int nDC);


/* IMPLEMENTATION */

// =============================================================================
// WildernessTrailCheck: Main function implementing the wilderness trail system,
// allowing wilderness classes to travel faster using their wilderness knowledge
// and also lead people, if party leader, through the trails. Wilderness levels
// are required to take the trails (travel DC / 4), while Wilderness Lore ranks
// are used to lower the travel DC for fortitude checks required to succeed the
// journey. Party leaders with wilderness knowledge can guide anyone through
// the trails, as they use their wilderness lore ranks to lower the travel DC
// for party members as well.
//
// Use: - call this function from generic triggers OnClick events
//      - a string variable WildJumpTo must be set on triggers, indicating
//        the waypoint destination tag
//      - an int variable WildDC can be used to customize the travel DC
// =============================================================================
int WildernessTrailCheck(int nDC = 18) {

  object oPC = GetEnteringObject();
  object oPartyLeader = GetFactionLeader(oPC);
  object oGuide = oPartyLeader;
  object oTarget;
  effect eFailure;
  int nGuideRanks = 0;
  int nGuideLevels = 0;
  int nPCLevels = 0;
  int nPCRanks = 0;
  string sMessage = "";

  // Get the waypoint destination
  oTarget = GetWaypointByTag(GetLocalString(OBJECT_SELF, "WildJumpTo"));
  // Get the Wilderness Lore levels and ranks from party leader
  if (GetArea(oTarget) == GetArea(oPartyLeader))
    if (GetHasWildernessRequisits(oPartyLeader)) {
      nGuideLevels = GetWildernessLevels(oPartyLeader);
      nGuideRanks = GetWildernessRanks(oPartyLeader);
    }
  // Get the Wilderness Lore levels and ranks from PC
  if (GetHasWildernessRequisits(oPC)) {
    nPCLevels = GetWildernessLevels(oPC);
    nPCRanks = GetWildernessRanks(oPC);
    // Use his own knowledge if more experienced
    if (nPCLevels > nGuideLevels) {
      nGuideLevels = nPCLevels;
      nGuideRanks = nPCRanks;
      oGuide = oPC;
    }
  }

  // The trail can be used only with some wilderness knowledge
  if (nGuideRanks > 0) {

    // Failure message if someone has wilderness knowledge but without enough levels
    if (oGuide == oPC)
      sMessage = "You have got some bruises trying to take this wilderness trail without enough experience.";
    else
      sMessage = "You have got some bruises trying to take this wilderness trail with help of an inexperienced guide.";
    // Get customized DC and adjust it if necessary
    nDC = GetWildernessDC(OBJECT_SELF, nDC) + GetWildernessDCAdj(oPC);
    // Checks if has enough wilderness knowledge (levels) to take the trail
    if (nGuideLevels >= (nDC / 4)) {
      // Failure message if the guide has enough levels
      sMessage = "You have got some bruises trying to take this wilderness trail.";
      // Lower the travel/trail DC based on wilderness knowledge
      nDC = ApplyWildernessBonusToDC(nGuideRanks, nDC);
      // Check if the PC can stand the journey
      if  (FortitudeSave(oPC, nDC) == 1) {
        AssignCommand(oPC, JumpToObject(oTarget));
        SendMessageToPC(oPC, "You succeeded taking that wilderness trail.");
        return TRUE;
      }
    }
  }

  // Set the default failure message if necessary
  if (sMessage == "")
    sMessage = "You have got some bruises trying to take this wilderness trail without help of an experienced guide.";
  // Has failed to use the trail
  eFailure = EffectDamage(nDC / 2, DAMAGE_TYPE_BLUDGEONING);
  ApplyEffectToObject(DURATION_TYPE_INSTANT, eFailure, oPC);
  SendMessageToPC(oPC, sMessage);
  return FALSE;
}


// =============================================================================
// WildernessRestCheck: Main function to simulate harsh environment conditions
// while resting and the knowledge of some classes to deal with that and help
// others as well. Players will need to succeed a rest check (fortitude check)
// to be able to rest under bad weather conditions. The rest DC will be lowered
// if the PC in question or his party leader has wilderness knowledge (party
// leaders use their wilderness knowledge to help party members near him,
// lowering the rest DC for them). It is also possible to force rest checks in
// any area regardless of weather conditions (snow area, for example).
//
// Use: - call this function from your OnPlayerRest script, just after the
//        start of rest
//      - an int variable WildRestDC can be used to customize the base rest DC
//      - an int variable WildRestCheck (with its value equals to 1) can be used
//        as flag to force a rest check, regardless of bad weather conditions
// =============================================================================
int WildernessRestCheck(object oPC, int nDC = 12) {

  object oArea = GetArea(oPC);
  object oPartyLeader = GetFactionLeader(oPC);
  int nWLRanksLeader;
  int nWLRanksPC = 0;

  // Get customized area rest DC if available
  nDC = GetWildernessRestDC(oArea, nDC);

  // Check if the conditions for resting checks were met
  if (nDC > 0) {

    // Get the Wilderness Lore ranks from party leader
    nWLRanksLeader = GetWildernessRanksPR(oPartyLeader);
    // If not leader, check if the PC has wilderness knowledge as well
    if (oPC != oPartyLeader && GetHasWildernessRequisits(oPC)) {
      nWLRanksPC = GetWildernessRanks(oPC);
      // Use his own wilderness knowledge if better
      if (nWLRanksPC > nWLRanksLeader)
        nWLRanksLeader = nWLRanksPC;
    }
    // Check if the leader is close (to prevent exploits) or has wilderness knowledge
    if (GetDistanceBetween(oPC, oPartyLeader) <= 15.0 || nWLRanksPC > 0) {
      // Lower the DC considering half of Wilderness Lore ranks
      nDC = ApplyWildernessBonusToDC(nWLRanksLeader, nDC);
    }
    // Make the rest check
    if (FortitudeSave(oPC, nDC) == 1) {
      SendMessageToPC(oPC, "You can stand the harsh environment conditions while resting.");
    } else {
      SendMessageToPC(oPC, "You could not stand the harsh environment conditions while resting.");
      AssignCommand(oPC, ClearAllActions());
      return FALSE;
    }
  }
  return TRUE;
}


// ============================================================================
// WildernessWarningCheck: Main function to give feedback from possible dangers
// in the wilderness based on wilderness lore skill checks. Party leaders with
// wilderness knowledge will issue warnings to party members.
//
// Use: - call this function from trigger/encounter OnEnter events
//      - an int variable WildDC can be used to customize the warning DC
//      - a string variable WildInfo can be used to customize the warning
//        message
// ============================================================================
int WildernessWarningCheck(int nDC = 20) {

  object oPC = GetEnteringObject();
  object oLeader;
  object oPartyMember;
  object oArea;
  effect eReflexBonus;
  string sWarningMsg;

  // Rangers, druids and barbarians have wilderness lore checks
  if (GetHasWildernessRequisits(oPC)) {

    // Prevent the use of the same warning object over and over again
    if (GetTag(OBJECT_SELF) != GetLocalString(oPC, "MRW")) {

      // Save the reference of the most recent warning object
      SetLocalString(oPC, "MRW", GetTag(OBJECT_SELF));
      // Get the DC and adjust it necessary
      nDC = GetWildernessDC(OBJECT_SELF, nDC) + GetWildernessDCAdj(oPC);

      // Grant a small reflex bonus (for 2 rounds) and a tiny amount of XP if sucessful
      if (GetIsWildernessCheckSuccessful(oPC, nDC, FALSE)) {

        GiveWildernessXP(oPC, nDC);
        eReflexBonus = ExtraordinaryEffect(EffectSavingThrowIncrease(SAVING_THROW_REFLEX, 2));
        sWarningMsg = GetWildernessInfo(OBJECT_SELF, "Beware of possible dangers around.");

        // Check what kind of warning must be issued
        oLeader = GetFactionLeader(oPC);
        if (GetIsObjectValid(oLeader) && (oLeader == oPC) &&
           GetIsPC(oPC) && (GetNumberPartyMembers(oPC) > 2)) {  // 2 here because of a bug
          // Issue an automatic warning as a party leader
          AssignCommand(oPC, SpeakString(sWarningMsg));
          // Give the warning bonus to closest party members (up to 15m)
          oPartyMember = GetFirstFactionMember(oPC, TRUE);
          while (GetIsObjectValid(oPartyMember)) {
            if (GetDistanceBetween(oPC, oPartyMember) <= 15.0)
              ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eReflexBonus, oPartyMember, 12.0f);
            oPartyMember = GetNextFactionMember(oPC);
          }
        } else {
          // Not a party leader, then no automatic warning/bonus for party members
          ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eReflexBonus, oPC, 12.0);
          SendMessageToPC(oPC, sWarningMsg);
        }

        return TRUE;
      }
    }
  }
  return FALSE;
}


//=============================================================================
// WildernessAreaCheck: Main function to simulate the knowledge of some classes
// about the wilderness, like the ability to avoid getting lost, to act like a
// guide, etc. A synergy bonus (+2) to other wilderness checks in the area will
// be granted upon a successful wilderness area check.
//
// Use: - call this function from area OnEnter events
//      - an int variable WildDC can be used to customize the area DC
//      - a string variable WildInfo can be used to customize the area
//        message
// ============================================================================
int WildernessAreaCheck(int nDC = 20) {

  object oPC = GetEnteringObject();
  object oArea;
  string sAreaTag;
  int bResult = FALSE;

  // Rangers, druids and barbarians have wilderness lore checks
  if (GetHasWildernessRequisits(oPC)) {

    oArea = GetArea(oPC);
    sAreaTag = GetTag(oArea);
    SetLocalInt(oPC, "WildBonus", 0);

    // Prevent the use of the same area transitions going back and forth again and again
    if (sAreaTag != GetLocalString(oPC, "MRA2") &&
        sAreaTag != GetLocalString(oPC, "MRA1")) {

      // Get the DC and adjust it if necessary
      nDC = GetWildernessDC(oArea, nDC) + GetWildernessDCAdj(oPC);
      // Expose the entire area map and grant a tiny amount of XP if sucessful
      if (GetIsWildernessCheckSuccessful(oPC, nDC, TRUE)) {
        ExploreAreaForPlayer(oArea, oPC);
        GiveWildernessXP(oPC, nDC);
        SendMessageToPC(oPC, GetWildernessInfo(oArea,
          "You have identified familiar terrain patterns using your outdoor skills."));
        SetLocalInt(oPC, "WildBonus", 2);
        bResult = TRUE;
      }
    }
    // Save the most recent areas to avoid exploits
    SetLocalString(oPC, "MRA2", GetLocalString(oPC, "MRA1"));
    SetLocalString(oPC, "MRA1", sAreaTag);
  }

  return bResult;
}


/* AUXILIARY FUNCTIONS */

//===============================
// Return if is a wilderness area
//===============================
int GetIsWildernessArea(object oArea) {

  return GetIsAreaNatural(oArea) == AREA_NATURAL &&
         GetIsAreaAboveGround(oArea) == AREA_ABOVEGROUND;
}

//===================================
// Return wilderness levels from a PC
//===================================
int GetWildernessLevels(object oPC) {

  return GetLevelByClass(CLASS_TYPE_RANGER, oPC) +
         ((GetLevelByClass(CLASS_TYPE_DRUID, oPC) + 
			GetLevelByClass(CLASS_TYPE_TOTEMIST, oPC))/2);
}

//================================
// Return wilderness synergy bonus
//================================
int GetWildernessSynergyBonus(object oPC) {

  return GetLocalInt(oPC, "WildBonus");
}

//==================================
// Return wilderness ranks from a PC
//==================================
int GetWildernessRanks(object oPC, int bIsTracking = FALSE) {

  int nRanks;
  int nLevels;
  int nMaxRanks;

  // Consider only ranger levels if tracking
  if (bIsTracking)
    nLevels = GetLevelByClass(CLASS_TYPE_RANGER, oPC);
  else
    nLevels = GetWildernessLevels(oPC);
  // The cap will increase a bit for every five levels
  nMaxRanks = nLevels + (nLevels / 5);
  // Ranks calculation based on perception/detection skills and levels
  nRanks = (GetSkillRank(SKILL_LISTEN, oPC) + GetSkillRank(SKILL_SEARCH, oPC) +
            GetSkillRank(SKILL_SPOT, oPC) + nLevels) / 3;
  // Force the cap, if necessary, to prevent "cherry picking" builds
  if (nRanks > nMaxRanks)
    nRanks = nMaxRanks;
  // Small bonus for active searchs
  if (GetDetectMode(oPC) == DETECT_MODE_ACTIVE)
    nRanks += 1;
  // Add synergy bonus if there is one
  nRanks += GetWildernessSynergyBonus(oPC);

  return nRanks;
}

//==============================================================
// Return wilderness lore ranks checking the prerequisites first
//==============================================================
int GetWildernessRanksPR(object oPC, int bIsTracking = FALSE) {

  if (GetHasWildernessRequisits(oPC))
    return GetWildernessRanks(oPC, bIsTracking);
  else
    return 0;
}

//==========================================================================
// Get the best wilderness lore ranks from closest party members (up to 15m)
//==========================================================================
int GetBestWildernessRanksFromParty(object oPC) {

  int nWLRanks;
  int nBestWLRanks = 0;
  object oPartyMember;

  oPartyMember = GetFirstFactionMember(oPC, TRUE);
  while (GetIsObjectValid(oPartyMember)) {
    if (GetDistanceBetween(oPC, oPartyMember) <= 15.0) {
      if (GetWildernessLevels(oPC) > 0) {
        nWLRanks = GetWildernessRanks(oPC);
        if (nWLRanks > nBestWLRanks)
          nBestWLRanks = nWLRanks;
      }
    }
    oPartyMember = GetNextFactionMember(oPC);
  }
  return nBestWLRanks;
}

//=========================================
// Return a customized message if available
//=========================================
string GetWildernessInfo(object oObject, string sMessage) {

  if (GetLocalString(oObject, "WildInfo") != "")
    return GetLocalString(oObject, "WildInfo");
  else
    return sMessage;
}

//===============================================
// Give XP reward based on character level and DC
//===============================================
void GiveWildernessXP(object oPC, int nDC) {

  int nXPBonus;

  // Higher lvls get less XP to balance the fact they succeed more often
  nXPBonus = nDC - GetHitDice(oPC);
  // Assure a minimum XP reward if necessary
  if (nXPBonus < 2)
    nXPBonus = 2;

  GiveXPToCreature(oPC, nXPBonus);
}

//==================================
// Return customized DC if available
//==================================
int GetWildernessDC(object oObject, int nDC) {

  if (GetLocalInt(oObject, "WildDC") > 0)
    return GetLocalInt(oObject, "WildDC");
  else {
    // Set the Area DC needed for tracking as well
    SetLocalInt(oObject, "WildDC", nDC);
    return nDC;
  }
}

//=====================================================================
// Return the rest DC if the right conditions are met or zero otherwise
//=====================================================================
int GetWildernessRestDC(object oArea, int nDC) {

  int nRestDC = GetLocalInt(oArea, "WildRestDC");
  int bBadWeather = GetWeather(oArea) != WEATHER_CLEAR;
  int bForceRestCheck = GetLocalInt(oArea, "WildRestCheck") > 0;

  // Use the default rest DC if a customized one is not available
  if (nRestDC == 0)
    nRestDC = nDC;

  // Check for conditions that require a resting check
  if (bForceRestCheck && bBadWeather)
    return nRestDC + 3;
  else
   if (bBadWeather || bForceRestCheck)
     return nRestDC;
   else
     return 0;
}

//============================================================================
// Return wilderness DC adjustment considering weather, time and racial traits
//============================================================================
int GetWildernessDCAdj(object oPC) {

  int nDC;

  // Set a higher DC for bad weather conditions
  if (GetWeather(GetArea(oPC)) == WEATHER_SNOW)
    nDC = 6;
  else
    if (GetWeather(GetArea(oPC)) == WEATHER_RAIN)
      nDC = 3;
    else
      nDC = 0;
  // Raise the DC for poor visibility conditions
  if (!GetIsDay()) {
    if (GetIsNight())
      nDC += 3;
    else  // Dawn or Dusk
      nDC += 2;
    // Racial adjustments
    if (GetHasFeat(FEAT_DARKVISION, oPC))
      nDC -= 2;
    else
      if (GetHasFeat(FEAT_LOWLIGHTVISION, oPC))
        nDC -= 1;
  }
  return nDC;
}

//=============================================
// Reduce the DC based on Wilderness Lore ranks
//=============================================
int ApplyWildernessBonusToDC(int nWLRanks, int nDC) {

  // Lower the DC considering half of Wilderness Lore ranks
  nDC -= (nWLRanks / 2);
  if (nDC < 1)
    nDC = 1;

  return nDC;
}

//=====================================================
// Return if a PC is eligible to have wilderness checks
//=====================================================
int GetHasWildernessRequisits(object oPC) {

  return (GetWildernessLevels(oPC) > 0) && GetIsWildernessArea(GetArea(oPC))
         && GetIsPC(oPC);
}

//=================================
// Execute a wilderness skill check
//=================================
int GetIsWildernessCheckSuccessful(object oPC, int nDC, int bShowFailure = TRUE) {

  int nRoll = d20();
  int nRanks = GetWildernessRanks(oPC);
  int nResult;

  // Skill check with auto failure and auto success variation implemented
  if (nRoll == 1)
    nResult = FALSE;
  else
   if (nRoll == 20)
     nResult = TRUE;
   else
     nResult = (nRoll + nRanks) >= nDC;
  // Skill check feedback
  if (nResult || bShowFailure) {
    SendMessageToPC(oPC, GetName(oPC) + " : Wilderness Lore : (" +
                    IntToString(nRoll) + " + " + IntToString(nRanks) + " = " +
                    IntToString(nRoll + nRanks) + " vs. DC: " + IntToString(nDC) + ")");
    FloatingTextStringOnCreature("Wilderness Lore: " +
      (nResult ? "*success*" : "*failure*"), oPC, FALSE);
  }
  return nResult;
}

//===========================================================
// Custom generic check without auto failure and auto success
//===========================================================
int CustomGenericCheck(object oPC, string sCheckDescription, int nRanks, int nDC) {

  int nRoll = d20();
  int nValue = nRoll + nRanks;
  int nResult = nValue >= nDC;

  SendMessageToPC(oPC, GetName(oPC) + " : " + sCheckDescription + " : " +
                 (nResult ? "*success*" : "*failure*") + " : (" +
                 IntToString(nRoll) + " + " + IntToString(nRanks) + " = " +
                 IntToString(nValue) + " vs. DC: " + IntToString(nDC) + ")");

  return nResult;
}

//:: void main () {}