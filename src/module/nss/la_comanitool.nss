//=============================================================================
//  Command Animal Tool
//
//  Created by: LoneAvenger
//  Version: 1.0
//  Latest revision: 19/Mar/2005
//
//  Druid/ranger tool to change the stealth mode of animal companions and
//  other creatures under their control (only creatures that can be affected
//  by animal empathy skill though).
//=============================================================================

#include "x2_inc_switches"

// ==========================================
// Remove the dominated effect from an animal
// ==========================================
void RemoveDominatedEffect(object oAnimal) {

  effect eLoop = GetFirstEffect(oAnimal);

  while (GetIsEffectValid(eLoop)) {
    if (GetEffectType(eLoop) == EFFECT_TYPE_DOMINATED)
      DelayCommand(1.0, RemoveEffect(oAnimal, eLoop));
    eLoop = GetNextEffect(oAnimal);
  }
}


void main() {

  int nEvent = GetUserDefinedItemEventNumber();
  object oPC;
  object oAnimal;
  int nDC;
  int nAssocType;
  int nRacialType;

  // * This code runs when the Unique Power property of the item is used
  // * Note that this event fires PCs only
  if (nEvent == X2_ITEM_EVENT_ACTIVATE) {

    oPC = GetItemActivator();
    oAnimal = GetItemActivatedTarget();

    if (GetIsObjectValid(oAnimal) && GetHasSkill(SKILL_ANIMAL_EMPATHY, oPC) &&
        GetMaster(oAnimal) == oPC) {

      nAssocType = GetAssociateType(oAnimal);
      nRacialType = GetRacialType(oAnimal);

      // Check for valid creatures
      if ((nAssocType == ASSOCIATE_TYPE_ANIMALCOMPANION ||
           nAssocType == ASSOCIATE_TYPE_DOMINATED ||
           nAssocType == ASSOCIATE_TYPE_SUMMONED) &&
          (nRacialType == IP_CONST_RACIALTYPE_ANIMAL ||
           nRacialType == IP_CONST_RACIALTYPE_MAGICAL_BEAST ||
           nRacialType == IP_CONST_RACIALTYPE_BEAST)) {

        // Check if associate is not in combat mode
        if (GetIsInCombat(oAnimal))
          SendMessageToPC(oPC, GetName(oAnimal) + " seems to ignore your command.");
        else {
          // Animal companions have a stronger connection with their masters, hence a lower DC
          if (nAssocType == ASSOCIATE_TYPE_ANIMALCOMPANION)
            nDC = GetHitDice(oAnimal);
          else
            if (nRacialType == IP_CONST_RACIALTYPE_ANIMAL)
              nDC = 15 + GetHitDice(oAnimal);
            else
              nDC = 19 + GetHitDice(oAnimal);
          // Change the stealth mode upon a successful animal empathy check
          if (GetIsSkillSuccessful(oPC, SKILL_ANIMAL_EMPATHY, nDC) == TRUE) {
            SetActionMode(oAnimal, ACTION_MODE_STEALTH, !GetStealthMode(oAnimal));
            if (GetStealthMode(oAnimal) == TRUE)
              SendMessageToPC(oPC, GetName(oAnimal) + " accepted your command to use the shadows.");
            else
              SendMessageToPC(oPC, GetName(oAnimal) + " accepted your command to leave the shadows.");
          } else {
            // There is a chance to lose control over dominated animals on failures
            if (nAssocType == ASSOCIATE_TYPE_DOMINATED && d10() < 5) {
              SendMessageToPC(oPC, GetName(oAnimal) + " has become restless.");
              RemoveDominatedEffect(oAnimal);
            } else
              SendMessageToPC(oPC, GetName(oAnimal) + " does not seem to understand your command.");
          }
        }
      }
    }
  }
}
