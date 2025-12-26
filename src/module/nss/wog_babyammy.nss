void main()
{

object oPC = GetPCSpeaker();

ActionPlayAnimation(ANIMATION_LOOPING_GET_MID, 1.0f, 3.0f);

ActionGiveItem(GetItemPossessedBy(OBJECT_SELF, "WoG_BabyAmmy"), oPC);

}
