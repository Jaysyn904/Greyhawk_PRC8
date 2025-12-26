// compat script for the existing WoG hitching rail

#include "x3_inc_horse"

void DismountWrapper()
{
    object horse = HorseDismount();
    // since the point is to leave horse and enter a
    // no horse area, drop from party
    RemoveHenchman(OBJECT_SELF, horse);
}

void main()
{
    object rail = OBJECT_SELF;
    object pc = GetLastUsedBy();
    if (HorseGetIsMounted(pc))
        DelayCommand(1.0, AssignCommand(pc, DismountWrapper()));
}
