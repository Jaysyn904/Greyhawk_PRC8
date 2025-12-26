// Tag-based script for an item that allows breathing water (or air) when worn.


#include "tk_inc_water"
#include "x2_inc_switches"


void main()
{
    // What event did we get?
    switch ( GetUserDefinedItemEventNumber() )
    {
        case X2_ITEM_EVENT_EQUIP:
                // Flag the wearer as being able to breathe water.
                SetWaterBreatheFromItem(GetPCItemLastEquippedBy());
                break;

        case X2_ITEM_EVENT_UNEQUIP:
                // Flag the wearer as no longer able to breathe water.
                ClearWaterBreatheFromItem(GetPCItemLastUnequippedBy());
                break;

        // Not handling acquire/unacquire, activation, spell cast, or on-hit cast.
    }

}

