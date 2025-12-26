void main()
{

object oPC = GetEnteringObject();

if (!GetIsPC(oPC)) return;

SpeakString("After squeezing past the boulders, you feel safe here.",TALKVOLUME_TALK);

}
