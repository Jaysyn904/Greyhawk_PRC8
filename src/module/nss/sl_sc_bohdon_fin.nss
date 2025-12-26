// SL_Bohdon starting conditional: Finishing the quest.

int StartingConditional()
{
    return GetLocalObject(OBJECT_SELF, "Need_To_Thank") == GetPCSpeaker();
}

