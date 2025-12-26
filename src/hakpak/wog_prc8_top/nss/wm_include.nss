
// Feb 3, 2008 - Nocturne
// original script renamed to wm_include_orig to hide it from all
// the files it is included in; this one is kept handy to not break
// customised spell/feat scripts since WoG doesn't use wild magic
int WildMagicOverride(object oArea = OBJECT_INVALID,
                      object oCaster = OBJECT_INVALID,
                      object oTarget = OBJECT_INVALID)
{
    return FALSE;
}

int NullMagicOverride(object oArea = OBJECT_INVALID,
                      object oCaster = OBJECT_INVALID,
                      object oTarget = OBJECT_INVALID)
{
    return FALSE;
}

