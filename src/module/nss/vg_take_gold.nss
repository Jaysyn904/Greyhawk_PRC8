void main()
{
object oPC = GetPCSpeaker();
int iGoldTaken = GetLocalInt(OBJECT_SELF,"GoldTaken"); // Determine how much gold to take from PC
TakeGoldFromCreature(iGoldTaken, oPC, TRUE); // Remove gold from the player
}
