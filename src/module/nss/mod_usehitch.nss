//::////////////////////////////////////////////////////////////////////////////
//:: FileName mod_usehitch
//::////////////////////////////////////////////////////////////////////////////
/*
    Supporting script for usable hitches that allow a PC to "drop off"
    their horse at a safe location and return for it later.
*/
//::////////////////////////////////////////////////////////////////////////////
//:: Created By: Jimmy Buffit
//:: Created On: July 14th, 2008
//::////////////////////////////////////////////////////////////////////////////

#include "x3_inc_horse"
void main()
{
object oPC = GetLastUsedBy();
object oHorse = HorseGetHorse(oPC);
object oHitch = OBJECT_SELF;

location lWaitHere = GetLocation(oHitch);

DelayCommand(0.1, RemoveHenchman(oPC, oHorse));
AssignCommand(oHorse, ClearAllActions(TRUE));
AssignCommand(oHorse, ActionDoCommand(SetFacingPoint(GetPosition(oHitch))));
SetAssociateState(NW_ASC_MODE_STAND_GROUND, TRUE, oHorse);
}
