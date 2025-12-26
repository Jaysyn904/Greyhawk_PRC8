//
//  NWIsHalforc
//
//  Check if the conversing object is a half-orc.
//
//  (c) Shir'le E. Illios, 2002 (shirle@drowwanderer.com)
//
////////////////////////////////////////////////////////
#include "prc_inc_racial"

int StartingConditional()
{
    return ( MyPRCGetRacialType( OBJECT_SELF ) == RACIAL_TYPE_HALFORC );
}

