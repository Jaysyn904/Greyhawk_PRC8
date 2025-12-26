// custom OnSpawn buff script for arcane caster

const int INSTANT = TRUE;

void buffSelf();

void main()
{
    ExecuteScript("x2_def_spawn", OBJECT_SELF);
    buffSelf();
}

void buffSelf()
{
    ActionCastSpellAtObject(SPELL_MAGE_ARMOR, OBJECT_SELF,
        METAMAGIC_ANY, FALSE, 0, PROJECTILE_PATH_TYPE_DEFAULT, INSTANT);

    ActionCastSpellAtObject(SPELL_PREMONITION, OBJECT_SELF,
        METAMAGIC_NONE, FALSE, 0, PROJECTILE_PATH_TYPE_DEFAULT, INSTANT);

    ActionCastSpellAtObject(SPELL_TRUE_SEEING, OBJECT_SELF,
        METAMAGIC_NONE, FALSE, 0, PROJECTILE_PATH_TYPE_DEFAULT, INSTANT);

    ActionCastSpellAtObject(SPELL_IMPROVED_INVISIBILITY, OBJECT_SELF,
        METAMAGIC_NONE, FALSE, 0, PROJECTILE_PATH_TYPE_DEFAULT, INSTANT);
}

