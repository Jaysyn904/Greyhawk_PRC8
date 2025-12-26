//
//  NWIsHalfelf
//
//  Check if the conversing object is a half-elf.
//
//  (c) Shir'le E. Illios, 2002 (shirle@drowwanderer.com)
//
////////////////////////////////////////////////////////
#include "prc_inc_racial"

int StartingConditional()
{
    return ( MyPRCGetRacialType( OBJECT_SELF ) == RACIAL_TYPE_HALFELF );
}

