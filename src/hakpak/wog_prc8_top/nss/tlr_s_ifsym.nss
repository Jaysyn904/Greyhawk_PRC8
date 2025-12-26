// Script conditional to show the symmetric options only when applicable.
// Created by: The Krit

#include "tlr_include"

int StartingConditional()
{
    return GetSymmetricPart(GetLocalInt(OBJECT_SELF, "ToModify")) >= 0;
}

