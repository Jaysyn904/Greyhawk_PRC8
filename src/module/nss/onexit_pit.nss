void main()
{

object oPC = GetExitingObject();

if (!GetIsPC(oPC)) return;

SetLocalInt(oPC, "NeedRope", 0);
SetLocalInt(oPC, "HenchRope", 0);

}

