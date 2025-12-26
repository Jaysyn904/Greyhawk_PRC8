//C.R.A.P. Container on open script - unique treasure

#include "crpi_tk_treasure"

void main()
{
    CRP_CreateTreasure(TREASURE_TYPE_UNIQUE, GetLastOpenedBy());
}

