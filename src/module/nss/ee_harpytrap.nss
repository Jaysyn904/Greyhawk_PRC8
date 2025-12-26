//This is a trap to lock a door behind a PC, as long as you call the door by the
//tag below, EE_Portcullis1

void main()
{

object oPC = GetEnteringObject();
    if (!GetIsPC(oPC)) return;
    int DoOnce = GetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF));
        if (DoOnce==TRUE) return;
        SetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF), TRUE);
        object oTarget;
        oTarget = GetObjectByTag("EE_Portcullis1");
        AssignCommand(oTarget, ActionCloseDoor(oTarget));
        SetLocked(oTarget, TRUE);
        FloatingTextStringOnCreature("A stone beneath your feet sinks slightly down, and your hear the grinding of metal behind you!", oPC);
}
