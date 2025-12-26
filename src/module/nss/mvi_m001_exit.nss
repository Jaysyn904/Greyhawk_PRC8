//Script for the "Leomund's Secure Shelter" scroll
//This script is placed on the "OnClicked" hook of the door in the Secure Shelter area
//It reads the PCs destination point and warps them back there upon exiting.  This variable
//is stored on the PC, so multiple PCs could have differing exit locations.

void main()
{
    object oPC = GetClickingObject();
    AssignCommand(oPC,ActionJumpToLocation(GetLocalLocation(oPC,"shelter_exit")));
}
