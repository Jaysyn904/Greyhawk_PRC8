// mage buffs a tank up instantly: this does not seem to work

const int INSTA_BUFF = TRUE;

void buffTank(object tank, string msg)
{
    if ( GetLocalInt(tank, "Buffed") )
    {
        if (dbg) PrintString("["+msg+"] " + GetName(tank) + " is already buffed");
        return;
    }

    if (dbg) PrintString("["+msg+"] " + GetName(OBJECT_SELF) + " buffing " + GetName(tank));
    SetLocalInt(tank, "Buffed", TRUE);

    // assortment of long-duration buffs for a tank
    ActionCastSpellAtObject(SPELL_BULLS_STRENGTH, tank,
        METAMAGIC_ANY, FALSE, 0, PROJECTILE_PATH_TYPE_DEFAULT, INSTA_BUFF);

    ActionCastSpellAtObject(SPELL_KEEN_EDGE, tank,
        METAMAGIC_ANY, FALSE, 0, PROJECTILE_PATH_TYPE_DEFAULT, INSTA_BUFF);

    ActionCastSpellAtObject(SPELL_FLAME_WEAPON, tank,
        METAMAGIC_ANY, TRUE, 0, PROJECTILE_PATH_TYPE_DEFAULT, INSTA_BUFF);

    ActionCastSpellAtObject(SPELL_LESSER_MIND_BLANK, tank,
        METAMAGIC_ANY, FALSE, 0, PROJECTILE_PATH_TYPE_DEFAULT, INSTA_BUFF);

    ActionCastSpellAtObject(SPELL_LESSER_MIND_BLANK, tank,
        METAMAGIC_ANY, FALSE, 0, PROJECTILE_PATH_TYPE_DEFAULT, INSTA_BUFF);

    ActionCastSpellAtObject(SPELL_IMPROVED_INVISIBILITY, tank,
        METAMAGIC_ANY, FALSE, 0, PROJECTILE_PATH_TYPE_DEFAULT, INSTA_BUFF);
}
