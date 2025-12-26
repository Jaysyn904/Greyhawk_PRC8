//Back-up script in case PC's come this way first

void main()
{

    object oPC = GetEnteringObject();
        if (!GetIsPC(oPC)) return;
    AssignCommand(GetObjectByTag("EE_Werewolf1"), ActionSpeakString("Destroy the intruders!"));
    AssignCommand(GetObjectByTag("EE_Werewolf2"), ActionSpeakString("Meatses!"));

    object oTarget;
    oTarget = GetObjectByTag("EE_FakeAngel1");
    DestroyObject(oTarget, 0.0);
    oTarget = GetObjectByTag("EE_FakeAngel2");
    DestroyObject(oTarget, 0.0);

}
