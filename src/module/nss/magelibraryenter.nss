//Put this script OnEnter
#include "prc_x2_itemprop"
void main()
{

object oPC = GetEnteringObject();

if (!GetIsPC(oPC)) return;

object oTarget;
object oItem;
oTarget = oPC;

oItem = GetItemPossessedBy(oTarget, "DMStartingToken");

itemproperty ipAdd;
ipAdd = ItemPropertySkillBonus(SKILL_LORE, 50);

IPSafeAddItemProperty(oItem, ipAdd);

}
