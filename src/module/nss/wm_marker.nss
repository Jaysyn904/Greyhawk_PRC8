// note: original file renamed so that I could avoid WildMagicOverride() call
// in many spell scripts without changing them all (Nocturne == lazy)
#include "wm_include_orig"
void main()
{
if (GetTag(OBJECT_SELF) == "WM_WILD") SetWMState(GetArea(OBJECT_SELF), WM_WILD);
else if (GetTag(OBJECT_SELF) == "WM_NULL") SetWMState(GetArea(OBJECT_SELF), WM_NULL);
DestroyObject(OBJECT_SELF);
}
