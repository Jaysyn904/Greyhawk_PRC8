//Used with the "Leomund's Secure Shelter scroll
//The custom portal that is created uses this script;  it stores the location of
//anyone using it, so that they can later be warped back after exiting the Shelter

#include "mvi_generic"

void main()
{
    SetLocalLocation(GetLastUsedBy(),"shelter_exit",GetLocalLocation(OBJECT_SELF,"shelter_exit"));
    beamMeUp(GetLastUsedBy(),GetObjectByTag(GetLocalString(OBJECT_SELF,"portal_dest")));
}
