//Just a basic script to allow PCs to jump via rope from one ship to another

void main()
{

object oPC = GetLastUsedBy();
    if (!GetIsPC(oPC)) return;

AssignCommand(oPC, ClearAllActions());
AssignCommand(oPC, ActionPlayAnimation(ANIMATION_LOOPING_GET_MID, 1.0f, 1.0f));
AssignCommand(oPC, ActionJumpToObject(GetObjectByTag("RopeSwing2")));

}
