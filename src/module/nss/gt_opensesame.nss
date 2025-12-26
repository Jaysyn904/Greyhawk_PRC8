void main()
{

object oPC = GetPCSpeaker();

object oTarget;
oTarget = GetObjectByTag("DoorShinyW");

SetLocked(oTarget, FALSE);

oTarget = GetObjectByTag("DoorShinyS");

SetLocked(oTarget, FALSE);

oTarget = GetObjectByTag("DoorShinyE");

SetLocked(oTarget, FALSE);

oTarget = GetObjectByTag("DoorShinyN");

SetLocked(oTarget, FALSE);

DelayCommand(2.0, FloatingTextStringOnCreature("You hear several faint clicks from within the door.  It is unlocked.", oPC));

object oItem;
oItem = GetItemPossessedBy(oPC, "StrangeKeyNE");

if (GetIsObjectValid(oItem))
   DelayCommand(1.0, DestroyObject(oItem));

oItem = GetItemPossessedBy(oPC, "StrangeKeyNew");

if (GetIsObjectValid(oItem))
   DelayCommand(1.0, DestroyObject(oItem));

oItem = GetItemPossessedBy(oPC, "StrangeKeySE");

if (GetIsObjectValid(oItem))
   DelayCommand(1.0, DestroyObject(oItem));

oItem = GetItemPossessedBy(oPC, "StrangeKeySW");

if (GetIsObjectValid(oItem))
   DelayCommand(1.0, DestroyObject(oItem));

}


