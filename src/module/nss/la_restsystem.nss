//=============================================================================
//  Wilderness Resting System
//
//  Created by: LoneAvenger
//  Version: 1.0
//  Latest revision: 19/Mar/2005
//
//  Flexible resting system (x rests per day) that takes harsh environment
//  conditions into account. This script uses the function WildernessRestCheck,
//  one of Wilderness Lore System core functions, to simulate harsh environment
//  conditions while resting and the knowledge of some classes to deal with that
//  and help others as well. Check the implementation of WildernessRestCheck
//  function for further details.
//=============================================================================

#include "la_wildlore"

const int RESTS_PER_DAY = 5;  // <- Set the number of rests per day here!

// ================================================
// Rest check function implementing x rests per day
// ================================================
int CanRest(object oPC) {

  int nRestHour = GetLocalInt(oPC, "RestHour");
  int nRestLeft = GetLocalInt(oPC,"RestLeft");
  int nNextDay = GetLocalInt(oPC, "RestNextDay");
  int nDay = GetCalendarDay();
  int nHour = GetTimeHour();

  // Initialize variable if first rest attempt
  if (nNextDay == 0) {
    nRestHour = nHour;
    SetLocalInt(oPC, "RestHour", nRestHour);
  }
  // Check if a new rest period has started
  if (nDay > nNextDay || (nDay == nNextDay && nHour >= nRestHour)) {
    nRestLeft = RESTS_PER_DAY;
    if (nHour < nRestHour)
      nNextDay = nDay;
    else
      nNextDay = nDay + 1;
    SetLocalInt(oPC, "RestNextDay", nNextDay);
  }
  // Decrease the number of rests available
  if (nRestLeft >= 0) {
    nRestLeft -= 1;
    SetLocalInt(oPC, "RestLeft", nRestLeft);
  }
  // Give feedback to player
  if (nRestLeft >= 0)
    SendMessageToPC(oPC, "You have " + IntToString(nRestLeft) + " rest(s) left.");
  else {
    SendMessageToPC(oPC, "You cannot rest again until the next hour " + IntToString(nRestHour) + ".");
  }

  return (nRestLeft >= 0);
}

// ============================
// Remove sleep effects from PC
// ============================
void RemoveSleepEffects(object oPC) {

  effect eLoop = GetFirstEffect(oPC);

  while (GetIsEffectValid(eLoop)) {
    if ((GetEffectType(eLoop) == EFFECT_TYPE_BLINDNESS) ||
        (GetEffectType(eLoop) == EFFECT_TYPE_DEAF))
      DelayCommand(1.0, RemoveEffect(oPC, eLoop));
    eLoop = GetNextEffect(oPC);
  }
}

// ==================
// Main rest fucntion
// ==================
void main() {

  object oPC = GetLastPCRested();
  effect eBlind = ExtraordinaryEffect(EffectBlindness());
  effect eDeaf = ExtraordinaryEffect(EffectDeaf());

  switch (GetLastRestEventType()) {
    case REST_EVENTTYPE_REST_STARTED:
      if (CanRest(oPC)) {
        // Simulate eyes closed
        ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eBlind, oPC, 30.0);
        // Elves/half-elves keep their audition sharp as they don't really sleep
        if (!GetHasFeat(FEAT_IMMUNITY_TO_SLEEP, oPC))
          ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eDeaf, oPC, 30.0);
        // Check resting under harsh environment conditions
        WildernessRestCheck(oPC);
      } else
        AssignCommand(oPC, ClearAllActions());
      break;
    case REST_EVENTTYPE_REST_FINISHED:
      RemoveSleepEffects(oPC);
      break;
    case REST_EVENTTYPE_REST_CANCELLED:
      RemoveSleepEffects(oPC);
      break;
    default:
      RemoveSleepEffects(oPC);
  }
}
