void main()
{

object oPC = GetEnteringObject();

if (!GetIsPC(oPC)) return;
    int DoOnce = GetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF));
        if (DoOnce==TRUE) return;
            SetLocalInt(OBJECT_SELF, GetTag(OBJECT_SELF), TRUE);

AssignCommand(GetObjectByTag("LadyKraven"),
ActionSpeakString("It ends here and it ends now! Destroy these interlopers!", TALKVOLUME_SHOUT));

}
