//::///////////////////////////////////////////////
//:: DEFAULT OOZE SCRIPT
//:: On UserDefined Script
//:: Originally By: El Magnifico Uno
//:: Modified By: Sir Otus
//:://////////////////////////////////////////////
//:: Cleanup: The Krit (partial)
//:://////////////////////////////////////////////
//:: Originally Created On: January 5, 2003
//:: Based on excellent scripts by Lord Emil & September
//:://////////////////////////////////////////////


// Seems to indicate which items are subject to the ooze attack,
// not necessarily metal.
int IsMetalItem(object oItem);

// Performs rust attack on oTarget.
// Be sure to check that oTarget is "metal" before calling this.
// If bTouchAttack is true, then a touch attack needs to be made.
// (Otherwise just the saving throw can sace oTarget.)
void RustAttack(object oPC, object oTarget, int bTouchAttack=TRUE);

// Returns the base AC (no armor bonus) of oArmor.
int GetItemBaseACValue(object oArmor);


void main()
{
  int nEventNum = GetUserDefinedEventNumber();

  // *************************************************************
  // HEARTBEAT -
  // *************************************************************
  if(nEventNum == 1001)
  {
    ActionRandomWalk();
  }

  // *************************************************************
  // PERCEIVE -
  // *************************************************************
  //else if(nEventNum == 1002)
  //{
  //}

  // *************************************************************
  // END OF COMBAT -
  // *************************************************************
  else if(nEventNum == 1003)
  {
    int nItemSlot;
    int nHoldsMetal = FALSE;
    object oPC = GetAttackTarget();
    if(oPC == OBJECT_INVALID) oPC = GetAttemptedAttackTarget();

    if(GetDistanceToObject(oPC) < 2.5)
    {
      for(nItemSlot=0;nItemSlot<13;nItemSlot++)
      {
        object oItem = GetItemInSlot(nItemSlot,oPC);
        if(IsMetalItem(oItem))
        {
          RustAttack(oPC,oItem);
          nHoldsMetal = TRUE;
          break;
        }
      }
      if(!nHoldsMetal)
      {
        object oItem = GetFirstItemInInventory(oPC);
        while(oItem != OBJECT_INVALID)
        {
          if(IsMetalItem(oItem))
          {
            RustAttack(oPC,oItem);
            break;
          }
          oItem = GetNextItemInInventory(oPC);
        }
      }
    }
  }


  // *************************************************************
  // ON CONVERSATION
  // *************************************************************
  //else if(nEventNum == 1004)
  //{
  //}


  // *************************************************************
  // ON ATTACKED
  // *************************************************************
  //else if(nEventNum == 1005)
  //{
  //}


  // *************************************************************
  // ON DAMAGED -
  // *************************************************************
  else if((nEventNum == 1006) || (nEventNum == 1007))
  {
    object oPC = GetLastDamager();

    // Abort if not in hand-to-hand combat.
    if ( GetDistanceToObject(oPC) > 4.5 )
        return;

    // Choose an item to target.
    object oTarget = GetItemInSlot(INVENTORY_SLOT_LEFTHAND,oPC);
    if ( !IsMetalItem(oTarget) ) // Non-metal in the off-hand does not protect the main weapon.
    {
        oTarget = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND,oPC);
        if ( oTarget == OBJECT_INVALID ) // Non-metal in both hands does protect the armor.
            oTarget = GetItemInSlot(INVENTORY_SLOT_CHEST,oPC);
    }

    // Burn the metal with acid.
    if ( IsMetalItem(oTarget) )
        RustAttack(oPC, oTarget, FALSE);
  }

  // *************************************************************
  // ON DEATH - Unreliable. Do not use.
  // *************************************************************
  //else if(nEventNum == 1007)
  //{
  //}


  // *************************************************************
  // ON DISTURBED
  // *************************************************************
  //else if(nEventNum == 1008)
  //{
  //}
}


// *************************************************************
// IS METAL ITEM
// *************************************************************
// Seems to indicate which items are subject to the ooze attack,
// not necessarily metal.
// Looks like someone copied a rust monster script but could not be bothered
// to rename functions to make sense. On the other hand, maybe the function
// is named properly and its implementation is seriously bugged. Guess I won't
// be renaming this either, but I'll make the implementation prettier.
int IsMetalItem(object oItem)
{
  switch (GetBaseItemType(oItem))
  {
    case BASE_ITEM_ARMOR:
            return GetItemBaseACValue(oItem) > 3;

    case BASE_ITEM_HELMET:
    case BASE_ITEM_LARGESHIELD:
    case BASE_ITEM_SMALLSHIELD:
    case BASE_ITEM_TOWERSHIELD:

    case BASE_ITEM_AMULET:
    case BASE_ITEM_BELT:
    case BASE_ITEM_BOOK:
    case BASE_ITEM_BOOTS:
    case BASE_ITEM_BRACER:
    case BASE_ITEM_CLOAK:
    case BASE_ITEM_CRAFTMATERIALMED:
    case BASE_ITEM_CRAFTMATERIALSML:
    case BASE_ITEM_ENCHANTED_POTION:
    case BASE_ITEM_ENCHANTED_SCROLL:
    case BASE_ITEM_ENCHANTED_WAND:
    case BASE_ITEM_GLOVES:
    case BASE_ITEM_HEALERSKIT:
    case BASE_ITEM_LARGEBOX:
    case BASE_ITEM_MAGICROD:
    case BASE_ITEM_MAGICSTAFF:
    case BASE_ITEM_MAGICWAND:
    case BASE_ITEM_POTIONS:
    case BASE_ITEM_RING:
    case BASE_ITEM_SCROLL:
    case BASE_ITEM_SPELLSCROLL:
    case BASE_ITEM_THIEVESTOOLS:
    case BASE_ITEM_TORCH:
    case BASE_ITEM_TRAPKIT:

    case BASE_ITEM_ARROW:
    case BASE_ITEM_BASTARDSWORD:
    case BASE_ITEM_BATTLEAXE:
    case BASE_ITEM_BOLT:
    case BASE_ITEM_BULLET:
    case BASE_ITEM_CBLUDGWEAPON:
    case BASE_ITEM_CLUB:
    case BASE_ITEM_CPIERCWEAPON:
    case BASE_ITEM_CSLASHWEAPON:
    case BASE_ITEM_CSLSHPRCWEAP:
    case BASE_ITEM_DAGGER:
    case BASE_ITEM_DART:
    case BASE_ITEM_DIREMACE:
    case BASE_ITEM_DOUBLEAXE:
    case BASE_ITEM_DWARVENWARAXE:
    case BASE_ITEM_GREATAXE:
    case BASE_ITEM_GREATSWORD:
    case BASE_ITEM_GRENADE:
    case BASE_ITEM_HALBERD:
    case BASE_ITEM_HANDAXE:
    case BASE_ITEM_HEAVYCROSSBOW:
    case BASE_ITEM_HEAVYFLAIL:
    case BASE_ITEM_KAMA:
    case BASE_ITEM_KATANA:
    case BASE_ITEM_KUKRI:
    case BASE_ITEM_LIGHTCROSSBOW:
    case BASE_ITEM_LIGHTFLAIL:
    case BASE_ITEM_LIGHTHAMMER:
    case BASE_ITEM_LIGHTMACE:
    case BASE_ITEM_LONGBOW:
    case BASE_ITEM_LONGSWORD:
    case BASE_ITEM_MORNINGSTAR:
    case BASE_ITEM_QUARTERSTAFF:
    case BASE_ITEM_RAPIER:
    case BASE_ITEM_SCIMITAR:
    case BASE_ITEM_SCYTHE:
    case BASE_ITEM_SHORTBOW:
    case BASE_ITEM_SHORTSPEAR:
    case BASE_ITEM_SHORTSWORD:
    case BASE_ITEM_SHURIKEN:
    case BASE_ITEM_SICKLE:
    case BASE_ITEM_SLING:
    case BASE_ITEM_THROWINGAXE:
    case BASE_ITEM_TWOBLADEDSWORD:
    case BASE_ITEM_WARHAMMER:
    case BASE_ITEM_WHIP:
            return TRUE;
  }
  return FALSE;
}


// *************************************************************
// RUST ATTACK
// *************************************************************
// Performs rust attack on oTarget.
// Be sure to check that oTarget is "metal" before calling this.
// If bTouchAttack is true, then a touch attack needs to be made.
// (Otherwise just the saving throw can sace oTarget.)
void RustAttack(object oPC, object oTarget, int bTouchAttack=TRUE)
{
    // Make the touch attack if needed.
    if( bTouchAttack )
        if ( TouchAttackMelee(oPC) == 0 )
            // Missed!
            return;


    // Determine item saving throw modifiers.
    int nBonus = 0;

    // Bonus based on base AC value.
    int nBaseAC = GetItemBaseACValue(oTarget);
    if ( nBaseAC > 7 )
        nBonus += 3;
    else if ( nBaseAC > 5 )
        nBonus += 2;
    else if ( nBaseAC > 3 )
        nBonus += 1;

    // Bonus for special item properties.
    if ( GetItemHasItemProperty(oTarget, ITEM_PROPERTY_AC_BONUS) )
        nBonus += 3;
    if ( GetItemHasItemProperty(oTarget, ITEM_PROPERTY_ATTACK_BONUS) )
        nBonus += 3;
    if ( GetItemHasItemProperty(oTarget, ITEM_PROPERTY_ENHANCEMENT_BONUS) )
        nBonus += 3;

    // Bonus for total number of item properties.
    itemproperty ipCounter = GetFirstItemProperty(oTarget);
    while ( GetIsItemPropertyValid(ipCounter) )
    {
        nBonus++;
        ipCounter = GetNextItemProperty(oTarget);
    }

    // Set up the saving throw.
    string sName = GetName(OBJECT_SELF);
    string sTarget = GetName(oTarget);
    FloatingTextStringOnCreature("The " + sName + " has splashed upon your " +
        sTarget + "...", oPC, FALSE);

    // Save?
    if ( ReflexSave(oPC, 15 - nBonus) )
        // Whew!
        DelayCommand(1.0, FloatingTextStringOnCreature("...but your " + sTarget +
            " resists the corrosive effects.", oPC, FALSE));
    else
    {
        // Drat.
        ApplyEffectToObject(DURATION_TYPE_INSTANT,
            EffectVisualEffect(VFX_FNF_GAS_EXPLOSION_NATURE), oPC);
        DelayCommand(1.0, FloatingTextStringOnCreature("...and the " + sName +
            "'s acidic secretions destroy your " + sTarget + "!", oPC, FALSE));
        DestroyObject(oTarget, 1.1);
    }
}

// Returns the base AC (no armor bonus) of oArmor.
int GetItemBaseACValue(object oArmor)
{
    // Find the largest AC bonus.
    int nACBonus = 0;
    itemproperty ipSearch = GetFirstItemProperty(oArmor);
    while ( GetIsItemPropertyValid(ipSearch) )
    {
        // Check for an AC bonus.
        if ( GetItemPropertyType(ipSearch) == ITEM_PROPERTY_AC_BONUS )
        {
            if (  GetItemPropertyCostTableValue(ipSearch) > nACBonus )
                nACBonus = GetItemPropertyCostTableValue(ipSearch);
        }
        // Update the loop.
        ipSearch = GetNextItemProperty(oArmor);
    }

    // Base is total minus bonus.
    return GetItemACValue(oArmor) - nACBonus;
}

