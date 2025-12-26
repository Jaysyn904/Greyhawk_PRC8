#include "pals_main"
/*
    PALS - Party Auto-Loot Split system.
    This automatically distributes party treasure through the group regardless of who picks it up.

    By: Tom 'Magi' Smallwood
    tomsmallwood@yahoo.com
    Version 1.0
    August 2002
*/

void main()
{
  //Take care of autospliting loot
  DoPALSAcquire(GetModuleItemAcquired(),GetItemPossessor(GetModuleItemAcquired()));
}
