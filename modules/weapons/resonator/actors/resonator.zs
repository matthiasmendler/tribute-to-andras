class TTAResonator : Weapon replaces Chaingun
{
    Default
    {
        Weapon.SelectionOrder 700;
        Weapon.AmmoType "Cell";
        Weapon.AmmoUse 1;
        Weapon.AmmoGive 40;
        Weapon.AmmoType2 "Cell";
        Weapon.AmmoUse2 5;
        Weapon.SlotNumber 4;
        Inventory.PickupMessage "Resonator acquired.";
    }

    States
    {
    Spawn:
        RZPK A -1;
        Stop;
    Ready:
        RZV1 A 1 A_WeaponReady;
        Loop;
    Deselect:
        RZV1 A 0 A_Light0;
        RZV1 A 1 A_Lower;
        Loop;
    Select:
        RZV1 A 1 A_Raise;
        Loop;
    Fire:
        RZV1 B 0 A_Light2;
        RZV1 B 0 A_GunFlash("PlasmaFlash", GFF_NOEXTCHANGE);
        RZV1 B 2 Bright A_FireProjectile("TTAResonatorPulse", 0, true, 0, -12);
        RZV1 C 2 A_Light1;
        RZV1 C 1 A_Light0;
        RZV1 A 1 A_ReFire;
        Goto Ready;
    PlasmaFlash:
        RZMF ABC 1 Bright;
        Stop;
    PlasmaBurstFlash:
        RZMF DEF 2 Bright;
        Stop;
    AltFire:
        RZV1 D 12 Bright;
        RZV1 E 0 A_Light2;
        RZV1 E 0 A_GunFlash("PlasmaBurstFlash", GFF_NOEXTCHANGE);
        RZV1 E 4 Bright A_FireProjectile("TTAResonatorBurst", 0, true, 0, -12);
        RZV1 C 4 A_Light1;
        RZV1 C 4 A_Light0;
        Goto Ready;
    }
}

class TTAResonatorPulse : Actor
{
    Default
    {
        Radius 3;
        Height 3;
        Speed 40;
        Damage 12;
        Projectile;
        RenderStyle "Normal";
        Alpha 1.0;
        SeeSound "weapons/plasmaf";
        DeathSound "weapons/plasmax";
    }

    States
    {
    Spawn:
        RZB1 AB 2 Bright;
        Loop;
    Death:
        RZB1 C 4 Bright;
        Stop;
    }
}

class TTAResonatorBurst : TTAResonatorPulse
{
    Default
    {
        Radius 5;
        Height 5;
        Speed 32;
        Damage 17;
    }

    States
    {
    Spawn:
        RZB2 AB 2 Bright;
        Loop;
    Death:
        RZB2 C 6 Bright;
        Stop;
    }
}
