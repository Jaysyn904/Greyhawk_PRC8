//C.R.A.P. Container on death script - unique treasure

#include "crpi_tk_treasure"

void main()
{
    CRP_CreateTreasure(TREASURE_TYPE_UNIQUE, GetLastKiller(), TRUE);
}
