void main()
{

object oPC = GetPCSpeaker();

object oTarget = GetObjectByTag("SpikedDoor");

SetLocked(oTarget, FALSE);

CreateItemOnObject("crpi_ironspikes", oPC);

}

