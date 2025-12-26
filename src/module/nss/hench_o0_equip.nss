#include "hench_i0_equip"
#include "prc_inc_spells"

void main()
{
    if (!HenchEquipAppropriateWeapons(OBJECT_SELF, -5., TRUE, PRCGetHasEffect(EFFECT_TYPE_POLYMORPH)))
    {
        ActionDoCommand(ActionContinueEquip(OBJECT_SELF, TRUE, 2));
    }
}
