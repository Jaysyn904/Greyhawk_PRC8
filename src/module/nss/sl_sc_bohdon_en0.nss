// SL_Bohdon starting conditional: Returned safely to Critwall, but not by PCSpeaker.
#include "x1_inc_plot"

int StartingConditional()
{
    return GetTag(GetArea(OBJECT_SELF)) == "SL_CritwallKeep"  &&
           GetLocalObject(OBJECT_SELF, "FOLLOWING") != GetPCSpeaker();
    // NOTE: Not checking if the local object is valid here so that no one
    //       can grab the quest cheaply if something odd happens to the original
    //       rescuer this close to the finish line.
}

