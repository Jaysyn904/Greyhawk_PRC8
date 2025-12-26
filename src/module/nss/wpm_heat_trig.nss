
int checkSlotForMetal(object pc, int slot, int minWeight, int dmg)
{
    object item = GetItemInSlot(slot, pc);
    if ( GetIsObjectValid(item) )
    {
        if (GetWeight(item) >= minWeight)
            return dmg;
    }
    return 0;
}

void main()
{
    object trig = OBJECT_SELF;
    object creature = GetEnteringObject();
    if ( !GetIsPC(creature) ) // assume summons & familiars have no items
        return;

    int dmgFactor = 0;
    string itemList = "";
    if (d20() + 40 > GetSpellResistance(creature))
    {
        // check for equipped metal items and tally damage
        // medium or heavy armor, large or tower shield, rings, helmet, bracers

        object armor = GetItemInSlot(INVENTORY_SLOT_CHEST, creature);
        if ( GetIsObjectValid(armor) && GetWeight(armor) >= 200) // weight of medium armor in 1/0 lbs
        {
            itemList += GetName(armor) + ", ";
            dmgFactor += 10;
        }

        object ring1 = GetItemInSlot(INVENTORY_SLOT_LEFTRING, creature);
        if ( GetIsObjectValid(ring1) )
        {
            itemList += GetName(ring1) + ", ";
            dmgFactor += 1;
        }
        object ring2 = GetItemInSlot(INVENTORY_SLOT_RIGHTRING, creature);
        if ( GetIsObjectValid(ring2) )
        {
            itemList += GetName(ring2) + ", ";
            dmgFactor += 1;
        }
        object bracers = GetItemInSlot(INVENTORY_SLOT_ARMS, creature);
        if ( GetIsObjectValid(bracers) && GetStringLeft(GetName(bracers), 6) != "Gloves")
        {
            itemList += GetName(bracers) + ", ";
            dmgFactor += 3;
        }
        object helm = GetItemInSlot(INVENTORY_SLOT_HEAD, creature);
        if ( GetIsObjectValid(helm) )
        {
            itemList += GetName(helm) + ", ";
            dmgFactor += 5;
        }
        object amulet = GetItemInSlot(INVENTORY_SLOT_NECK, creature);
        if ( GetIsObjectValid(amulet) )
        {
            itemList += GetName(amulet) + ", ";
            dmgFactor += 3;
        }
    }

    if ( GetIsPC(creature) )
    {
        if (dmgFactor == 0)
        {
            FloatingTextStringOnCreature("You feel a mild sensation of heat, but no ill effects.", creature, FALSE);
            return;
        }
        else
        {
            FloatingTextStringOnCreature("The metal items you are wearing heat up and burn you!", creature, FALSE);
            FloatingTextStringOnCreature("(items that burn: " + itemList + ")", creature, FALSE);
        }
    }

    int dd = GetLocalInt(trig, "BaseDamage");
    int dmg = dd*dmgFactor;

    effect burn = EffectDamage(dmg, DAMAGE_TYPE_FIRE);
    effect visual = EffectVisualEffect(VFX_COM_HIT_FIRE);
    effect linked = EffectLinkEffects(visual, burn);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, linked, creature);
}
