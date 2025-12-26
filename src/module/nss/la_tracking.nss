//=============================================================================
//  Wilderness Tracking System
//
//  Created by: LoneAvenger
//  Based on: HCR Tracking script (big thanks to HCR team)
//  Version: 1.0
//  Latest revision: 19/Mar/2005
//
//  Highly modified version of HCR Tracking script integrated with Wilderness
//  Lore System, featuring several levels of details about tracked creatures,
//  wilderness lore bonus when tracking favored enemies, wilderness lore synergy
//  bonus, DC adjustments based on area, weather, time, creature size and more.
//  Also, there is a half-hour delay for consecutive tracking attempts at the
//  same spot or no delay at all if the distance between attempts is above 30m.
//=============================================================================

#include "x2_inc_switches"
#include "la_wildlore"

//==========================================================================
// Return creature DC adjustments based on size, weight and some more things
//==========================================================================
int GetCreatureDCAdj(object oCritter) {

 int nDCAdj;

  // Size adjustment
  switch (GetCreatureSize(oCritter)) {
    case CREATURE_SIZE_TINY: nDCAdj = 2; break;
    case CREATURE_SIZE_SMALL: nDCAdj = 1; break;
    case CREATURE_SIZE_MEDIUM: nDCAdj = 0; break;
    case CREATURE_SIZE_LARGE: nDCAdj = -1; break;
    case CREATURE_SIZE_HUGE: nDCAdj = -2; break;
    default: nDCAdj = -10; break;  // CREATURE_SIZE_INVALID
  }
  // Extra load makes tracking easier
  nDCAdj -= (GetWeight(oCritter) / 1000);
  // Experienced creatures are harder to track
  nDCAdj += (GetHitDice(oCritter) / 3);
  // Creatures in stealth mode are considered as trying to hide their trails
  if (GetStealthMode(oCritter) == STEALTH_MODE_ACTIVATED)
    nDCAdj += 5;
  // Creatures with Trackless Step feat are always trying to hide their trails
  if (GetHasFeat(FEAT_TRACKLESS_STEP, oCritter))
    nDCAdj += 5;
  return nDCAdj;
}

//============================================
// Give information about the tracked creature
//============================================
void GiveTrackingInfo(float fFacing, object oTracker, object oCritter, int nAboveDC, float fDistance) {

  int iFacing;
  int nRacialType = GetRacialType(oCritter);
  string sRace;
  string sDistance;
  string sDirection;

  // Creature hints
  if (nAboveDC <= 6) {
    switch (GetCreatureSize(oCritter)) {
      case CREATURE_SIZE_TINY: sRace = "A tiny creature"; break;
      case CREATURE_SIZE_SMALL: sRace = "A small creature"; break;
      case CREATURE_SIZE_MEDIUM: sRace = "A medium creature"; break;
      case CREATURE_SIZE_LARGE: sRace = "A large creature"; break;
      case CREATURE_SIZE_HUGE: sRace = "A huge creature"; break;
      default: sRace = "An odd creature"; break;
    }
  } else
    if (nAboveDC >= 25)
      sRace = GetName(oCritter);
    else
      switch(nRacialType) {
        case RACIAL_TYPE_ABERRATION: sRace = "An aberration"; break;
        case RACIAL_TYPE_ANIMAL: sRace = "An animal"; break;
        case RACIAL_TYPE_BEAST: sRace = "A beast"; break;
        case RACIAL_TYPE_CONSTRUCT: sRace = "A construct"; break;
        case RACIAL_TYPE_DRAGON: sRace = "A dragon"; break;
        case RACIAL_TYPE_DWARF: sRace = "A dwarf"; break;
        case RACIAL_TYPE_ELEMENTAL: sRace = "An elemental"; break;
        case RACIAL_TYPE_ELF: sRace = "An elf"; break;
        case RACIAL_TYPE_FEY: sRace = "A fey"; break;
        case RACIAL_TYPE_GIANT: sRace = "A giant"; break;
        case RACIAL_TYPE_GNOME: sRace = "A gnome"; break;
        case RACIAL_TYPE_HALFELF: sRace = "A half-elf"; break;
        case RACIAL_TYPE_HALFLING: sRace = "A halfling"; break;
        case RACIAL_TYPE_HALFORC: sRace = "A half-orc"; break;
        case RACIAL_TYPE_HUMAN: sRace = "A human"; break;
        case RACIAL_TYPE_HUMANOID_GOBLINOID: sRace = "A goblinlike creature"; break;
        case RACIAL_TYPE_HUMANOID_MONSTROUS: sRace = "A monstrous creature"; break;
        case RACIAL_TYPE_HUMANOID_ORC: sRace = "An orclike creature"; break;
        case RACIAL_TYPE_HUMANOID_REPTILIAN: sRace = "A reptilianlike creature"; break;
        case RACIAL_TYPE_INVALID: sRace = "An odd thing"; break;
        case RACIAL_TYPE_MAGICAL_BEAST: sRace = "An unusual creature"; break;
        case RACIAL_TYPE_OOZE: sRace = "An ooze"; break;
        case RACIAL_TYPE_OUTSIDER: sRace = "An outsider"; break;
        case RACIAL_TYPE_SHAPECHANGER: sRace = "A possible shapechanger"; break;
        case RACIAL_TYPE_UNDEAD: sRace = "An undead"; break;
        case RACIAL_TYPE_VERMIN: sRace = "A vermin"; break;
        default: sRace = "An unknown creature"; break;
      }

  // Distance hints
  if (nAboveDC < 10)
    sDistance = " is ";
  else
    if (nAboveDC > 20)
      sDistance = " seems to be about " + IntToString(FloatToInt(fDistance))+ "m ";
    else {
      if (fDistance > 120.0) sDistance = " seems to be very far ";
      else if (fDistance > 80.0) sDistance = " seems to be far ";
      else if (fDistance > 40.0) sDistance = " is not too far ";
      else if (fDistance > 10.0) sDistance = " is near ";
      else sDistance = " is close ";
    }

  // Direction hints
  if (nAboveDC <= 3)
    sDirection = "somewhere in this area";
  else {
    if (fFacing >= 360.0)
      fFacing = 720.0 - fFacing;
    if (fFacing < 0.0)
      fFacing += 360.0;
    iFacing = FloatToInt(fFacing);

    if (iFacing >= 338 || iFacing <=  22) sDirection = "to the E";
    else if (iFacing >=  23 && iFacing <=  67) sDirection = "to the NE";
    else if (iFacing >=  68 && iFacing <= 112) sDirection = "to the N";
    else if (iFacing >= 113 && iFacing <= 157) sDirection = "to the NW";
    else if (iFacing >= 158 && iFacing <= 202) sDirection = "to the W";
    else if (iFacing >= 203 && iFacing <= 247) sDirection = "to the SW";
    else if (iFacing >= 248 && iFacing <= 292) sDirection = "to the S";
    else if (iFacing >= 293 && iFacing <= 337) sDirection = "to the SE";
  }

  SendMessageToPC(oTracker, sRace + sDistance + sDirection);
}

//=========================================================
// Return tracking bonus if the creature is a favored enemy
//=========================================================
int GetFETrackingBonus(object oRanger, object oCritter) {

  int bBonus = FALSE;

  switch(GetRacialType(oCritter)) {
    case RACIAL_TYPE_ABERRATION:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_ABERRATION, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_ANIMAL:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_ANIMAL, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_BEAST:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_BEAST, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_CONSTRUCT:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_CONSTRUCT, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_DRAGON:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_DRAGON, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_DWARF:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_DWARF, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_ELEMENTAL:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_ELEMENTAL, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_ELF:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_ELF, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_FEY:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_FEY, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_GIANT:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_GIANT, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_GNOME:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_GNOME, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_HALFELF:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_HALFELF, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_HALFLING:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_HALFLING, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_HALFORC:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_HALFORC, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_HUMAN:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_HUMAN, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_HUMANOID_GOBLINOID:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_GOBLINOID, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_HUMANOID_MONSTROUS:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_MONSTROUS, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_HUMANOID_ORC:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_ORC, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_HUMANOID_REPTILIAN:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_REPTILIAN, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_MAGICAL_BEAST:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_MAGICAL_BEAST, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_OOZE: break;
    case RACIAL_TYPE_OUTSIDER:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_OUTSIDER, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_SHAPECHANGER:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_SHAPECHANGER, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_UNDEAD:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_UNDEAD, oRanger))
           bBonus = TRUE;
         break;
    case RACIAL_TYPE_VERMIN:
         if (GetHasFeat(FEAT_FAVORED_ENEMY_VERMIN, oRanger))
           bBonus = TRUE;
         break;
  }

  if (bBonus) {
    return ((GetLevelByClass(CLASS_TYPE_RANGER, oRanger) / 5) + 
			(GetLevelByClass(CLASS_TYPE_TOTEMIST, oRanger) / 5 + 1));
  } else
    return 0;
}

//=======================
// Main tracking function
//=======================
void main() {

  int nEvent = GetUserDefinedItemEventNumber();
  int nDC = 20;
  int nAreaDC;
  int nDistDCAdj;
  int nNth = 1;
  int nWLRanks;
  int nRoll;
  int nFound = 0;
  object oTracker;
  object oCritter;
  object oArea;
  string sTrackingArea;
  float fDistance;
  vector vCreature;
  location locTracking;

  // * This code runs when the Unique Power property of the item is used
  // * Note that this event fires PCs only
  if (nEvent == X2_ITEM_EVENT_ACTIVATE)  {

    oTracker = GetItemActivator();
    oArea = GetArea(oTracker);

    // Quit if does not have ranger levels
    if (GetLevelByClass(CLASS_TYPE_RANGER, oTracker) == 0)
      return;
    // Quit if is not wilderness area
    if (!GetIsWildernessArea(oArea)) {
      SendMessageToPC(oTracker, "It is impossible to sort out tracks here.");
      return;
    }
    // Cannot concentrate to find tracks while in combat
    if (GetIsInCombat(oTracker)) {
      SendMessageToPC(oTracker, "You cannot start tracking right now.");
      return;
    }
    // Prevent players from tracking again and again at the same spot without delay
    locTracking = GetLocation(oTracker);
    sTrackingArea = GetTag(oArea) + IntToString(GetTimeHour()) + IntToString(GetTimeMinute());
    if (sTrackingArea == GetLocalString(oTracker, "TrackingArea") &&
        GetDistanceBetweenLocations(locTracking, GetLocalLocation(oTracker, "TrackingSpot")) <= 30.0) {
      SendMessageToPC(oTracker, "You already tried to sort out tracks around here not long ago.");
      return;
    } else {
      SetLocalString(oTracker, "TrackingArea", sTrackingArea);
      SetLocalLocation(oTracker, "TrackingSpot", locTracking);
      SendMessageToPC(oTracker, "Looking for tracks...");
    }

    nWLRanks = GetWildernessRanks(oTracker, TRUE);
    nAreaDC = GetWildernessDC(oArea, nDC) + GetWildernessDCAdj(oTracker);

    // Check area for tracks of all creatures
    oCritter = GetNearestObject(OBJECT_TYPE_CREATURE, oTracker, nNth);
    while (GetIsObjectValid(oCritter)) {

      // Prevent tracking party members and certain creatures
      if (!GetFactionEqual(oTracker, oCritter) && !GetLocalInt(oCritter, "NOTRACK")) {

        fDistance = GetDistanceBetween(oCritter, oTracker);
        nDistDCAdj = FloatToInt(fDistance / 10.0);
        nRoll = d20() + nWLRanks + GetFETrackingBonus(oTracker, oCritter);
        nDC = nAreaDC + nDistDCAdj + GetCreatureDCAdj(oCritter);

        if (nRoll >= nDC) {
          nFound++;
          vCreature = GetPosition(oCritter);
          AssignCommand(oTracker, SetFacingPoint(vCreature));
          AssignCommand(oTracker, GiveTrackingInfo(GetFacing(oTracker), oTracker, oCritter, nRoll - nDC, fDistance));
        }
      }
      nNth++;
      oCritter = GetNearestObject(OBJECT_TYPE_CREATURE, oTracker, nNth);
    }
    if (nFound == 0)
      SendMessageToPC(oTracker, "You were unable to find tracks around here.");
   }
}
