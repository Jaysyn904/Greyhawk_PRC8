// "Text appears when" the PC speaker has no clerical levels.
#include "prc_class_const"
int StartingConditional()
{
    return (GetLevelByClass(CLASS_TYPE_CLERIC, GetPCSpeaker()) || GetLevelByClass(CLASS_TYPE_FAVOURED_SOUL, GetPCSpeaker()) == 0);
}

