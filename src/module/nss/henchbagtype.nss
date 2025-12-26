/* This script has the function that creates a bag of some sort on a PC that
 * serves as a way to transfer items to and from familiars and animal companions.
 * This is part of the henchman AI.
 */
/* This script used to be really a waste of resources, so I changed it to make
 * it better. -- The Krit
 */


// The ResRef of the item to create.
const string HENCH_CONTAINER_RESREF = "NW_IT_CONTAIN001";


// Creates a bag on oTarget for holding OBJECT_SELF's inventory. Returns the bag.
object CreateInventoryBag(object oTarget);
object CreateInventoryBag(object oTarget)
{
    object oBag = CreateItemOnObject(HENCH_CONTAINER_RESREF, oTarget, 1, "HenchmanInv");
    SetName(oBag, "Inventory of " + GetName(OBJECT_SELF));
    SetIdentified(oBag, TRUE);

    // So we can easily find this exact bag later.
    SetLocalObject(OBJECT_SELF, "HenchBag", oBag);

    return oBag;
}


// Returns the inventory bag previously created for the caller. This might be
// an invalid object (distinct from OBJECT_INVALID).
object GetInventoryBag();
object GetInventoryBag()
{
    return GetLocalObject(OBJECT_SELF, "HenchBag");
}

