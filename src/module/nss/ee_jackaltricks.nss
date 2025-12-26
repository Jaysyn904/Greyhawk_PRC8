void main()
{

    object oPC = GetEnteringObject();
        if (!GetIsPC(oPC)) return;
        int DoOnce = GetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF));
        if (DoOnce==TRUE) return;

SetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF), TRUE);
    AssignCommand(GetObjectByTag("EE_FakeJackal1"), ActionSpeakString("HELP!  HELP US!  THEY'RE EATING US ALIVE!"));
    PlaySound("as_pl_ailingm3");
    DelayCommand(4.0, AssignCommand(GetObjectByTag("EE_FakeJackal2"), ActionSpeakString("Please, please aid us!  I can't hold out much longer!")));
    PlaySound("as_pl_ailingf3");
    DelayCommand(8.0, AssignCommand(GetObjectByTag("EE_FakeJackal1"), ActionSpeakString("Oh Cuthbert!  Please aid us!")));
    PlaySound("as_pl_ailingm4");
    DelayCommand(12.0, AssignCommand(GetObjectByTag("EE_FakeJackal2"), ActionSpeakString("Please, if you help us, we'll do anything, ANYTHING!")));
    PlaySound("as_pl_ailingf4");
}
