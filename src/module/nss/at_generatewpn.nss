#include "mrl_weapongen"

// For Merle's Random Weapon Generator
// Created By:   Merle (merle.nwn@gmail.com)
// Last updated: May 8, 2006


void main()
{
    object oPC = GetLastSpeaker();
    object oWeapon = CreateRandomWeapon(OBJECT_SELF, oPC, FEAT_CHECK_NO, LEVEL_CHECK_YES);
    ActionGiveItem(oWeapon, oPC);
}
