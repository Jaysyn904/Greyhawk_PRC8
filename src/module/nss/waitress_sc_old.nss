// Script Conditional for the interactive waitress convo:
// taking an order from an old customer.

#include "waitress_inc"

int StartingConditional()
{
    return GetLocalInt(OBJECT_SELF, WAITRESS_FLAG_TAKINGORDER)  &&
           !GetLocalInt(OBJECT_SELF, WAITRESS_FLAG_NEWCUSTOMER);
}
