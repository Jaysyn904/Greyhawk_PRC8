//C.R.A.P. Container on death script - low treasure

#include "crpi_tk_treasure"

void main()
{
    CRP_CreateTreasure(TREASURE_TYPE_LOW, GetLastKiller(), TRUE);
}
