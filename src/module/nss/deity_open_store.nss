// "Actions taken": open a temple's store.

#include "deity_include"

void main()
{
    object oPC = GetPCSpeaker();
    object oStore = OBJECT_INVALID;
    string sStoreTag = "Temple_Store" + GetLocalString(OBJECT_SELF, "Temple_Store_Suffix");

    // Some temples have special stores for higher-level PCs.
    // (The cut-off could be controlled by a local on the NPC speaker,
    //  but a flat cut-off works for now.)
    if ( GetHitDice(oPC) >= 12 )
        oStore = GetNearestObjectByTag(sStoreTag + "2");
    // Get the usual store?
    if ( oStore == OBJECT_INVALID )
        oStore = GetNearestObjectByTag(sStoreTag);

    // Make sure the holy symbol is for sale (in infinite supply).
    if ( GetItemPossessedBy(oStore, "HolySymbol") == OBJECT_INVALID )
    {
        object oSymbol =
            CreateItemOnObject(GetDeityHolySymbol(GetDeityIndex(OBJECT_SELF)), oStore);
        SetInfiniteFlag(oSymbol);
    }

    // Open the store (no appraise check).
    OpenStore(oStore, oPC);
}
