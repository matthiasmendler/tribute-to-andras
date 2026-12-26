// IQM pistol replacement using decoupled animations.
class TTABubbletron : Pistol replaces Pistol
{
    int burstTimer;
    enum EModelIndexes { MI_BODY = 0, MI_BURST = 1 }

    action void A_BubbletronBurst()
    {
        invoker.burstTimer = 2;
        double sc = frandom[bubbletronfx](0.7, 1.15);
        invoker.SetNamedBoneScaling('gun.muzzleflash', (sc, sc, sc), SB_ADD, 0.0);
        invoker.SetNamedBoneRotationAngles('gun.muzzleflash', 0, frandom[bubbletronfx](-140, 140), 0, SB_ADD, 0.0);
        invoker.A_ChangeModel("", MI_BURST, modelpath:"models/bubbletron", model:"burst.iqm");
    }

    // The exported antenna bone at the firing pose is IQM (136.57, 0, -1.5).
    // MODELDEF maps it into view space: forward 68.285, right 14, up -15.5.
    // Choose a point along the same screen ray at 18 world units of depth.
    // This avoids putting the physical projectile far in front of the player.
    // This is a fixed HUD-to-world conversion, not the actor-world bone API.
    action void A_FireBubbletron()
    {
        if (!player || !invoker.DepleteAmmo(false, true)) return;

        double stretch = max(0.01, level.pixelstretch);
        double viewPitch = atan2(sin(pitch)*stretch, cos(pitch));
        Vector3 forward = (cos(angle)*cos(viewPitch), sin(angle)*cos(viewPitch), -sin(viewPitch)/stretch);
        Vector3 right = (sin(angle), -cos(angle), 0);
        Vector3 up = (cos(angle)*sin(viewPitch), sin(angle)*sin(viewPitch), cos(viewPitch)/stretch);
        double MuzzleDepth = 18.0;
        double ModelMuzzleDepth = 68.285;
        Vector3 muzzle = forward*MuzzleDepth
                       + right*(MuzzleDepth*14.0/ModelMuzzleDepth)
                       - up*(MuzzleDepth*15.5/ModelMuzzleDepth);

        // A HUD model is drawn even through nearby scenery. Clip the spawn
        // point back toward the eye if a wall or actor is closer than the tip.
        double eyeOffset = player.viewz-pos.z;
        double muzzleDistance = muzzle.Length();
        FLineTraceData obstruction;
        if (LineTrace(atan2(muzzle.y,muzzle.x), muzzleDistance,
                      -atan2(muzzle.z,muzzle.XY.Length()),
                      TRF_SOLIDACTORS|TRF_BLOCKSELF, eyeOffset + floorclip,
                      0, 0, obstruction))
        {
            muzzle *= max(0.0, obstruction.Distance-1.5)/max(0.01,muzzleDistance);
        }

        // Aim toward the existing Doom autoaim/crosshair direction. Converge
        // at the object under the crosshair when it is within range.
        double aimPitch = AimLineAttack(angle, 1024.0);
        Vector3 aimDir = (cos(angle)*cos(aimPitch), sin(angle)*cos(aimPitch), -sin(aimPitch));
        FLineTraceData aimed;
        double aimDistance = 1024.0;
        if (LineTrace(angle, aimDistance, aimPitch, 0, eyeOffset + floorclip, 0, 0, aimed))
            aimDistance = max(24.0, aimed.Distance);

        Vector3 spawnOffset = muzzle + (0,0,eyeOffset-0.5);
        let pulse = Spawn("TTABubbletronPulse", Vec3Offset(spawnOffset.x,spawnOffset.y,spawnOffset.z), NO_REPLACE);
        if (pulse)
        {
            pulse.target = self;
            Vector3 direction = aimDir*aimDistance - muzzle;
            direction /= max(0.001,direction.Length());
            pulse.angle = atan2(direction.y,direction.x);
            pulse.vel = direction*pulse.speed;
            pulse.CheckMissileSpawn(0); // Validate without advancing the visible pulse.
        }
        A_BubbletronBurst();
        A_StartSound("weapons/plasmaf", CHAN_WEAPON);
    }

    override void DoEffect()
    {
        Super.DoEffect();
        if (burstTimer > 0 && --burstTimer == 0)
        {
            A_ChangeModel("", MI_BURST, flags:CMDL_HIDEMODEL);
        }
    }

    Default
    {
        +DECOUPLEDANIMATIONS
        +WEAPON.NOAUTOFIRE
        Weapon.SlotNumber 2;
        Weapon.AmmoType "Clip";
        Weapon.AmmoUse 1;
        Weapon.AmmoGive 20;
        Weapon.BobStyle 'InverseSmooth';
        Weapon.BobSpeed 1.0;
        Weapon.BobRangeX 0.4;
        Weapon.BobRangeY 0.25;
        Inventory.PickupMessage "Bubbletron acquired.";
        Tag "Bubbletron";
    }

    override void AttachToOwner(Actor other)
    {
        Super.AttachToOwner(other);
        if (owner) bDECOUPLEDANIMATIONS = true;
    }

    States
    {
    Spawn:
        BTRG Z -1 NoDelay { bDECOUPLEDANIMATIONS = false; }
        Stop;

    Select:
        BTRG A 0
        {
            A_WeaponOffset(0, WEAPONTOP);
            A_SetAnimation("bubbletron_select", flags:SAF_INSTANT);
        }
        BTRG A 9 A_WeaponReady(WRF_NOFIRE|WRF_NOBOB);
        Goto Ready;

    Deselect:
        BTRG A 9 A_SetAnimation("bubbletron_deselect");
        BTRG A 0 A_Lower;
        Wait;

    Ready:
        BTRG A 1
        {
            A_SetAnimation("bubbletron_idle", flags:SAF_LOOP|SAF_NOOVERRIDE);
            A_WeaponReady(WRF_ALLOWRELOAD|WRF_NOBOB);
        }
        Loop;

    Fire:
        // The animation presses the rear thumb button over the first two tics.
        BTRG A 2 A_SetAnimation("bubbletron_fire", flags:SAF_INSTANT);
        BTRG A 9
        {
            A_FireBubbletron();
        }
        Goto Ready;

    AltFire:
        BTRG A 70 A_SetAnimation("bubbletron_inspect");
        Goto Ready;

    Reload:
        BTRG A 35 A_SetAnimation("bubbletron_charge");
        Goto Ready;
    }
}

// The Resonator's small pulse with independently specified collision,
// visible sprite and shader radii; average damage is increased by 50%.
class TTABubbletronPulse : Actor
{
    const LensRadius = 3.0;
    Default
    {
        Radius 1;
        Height 1;
        Speed 40;
        // Old 8..32 damage, scaled by 3/2 with unbiased integer rounding.
        DamageFunction ((random[BubbletronDamage](8, 32) * 3 + random[BubbletronRound](0, 1)) / 2);
        Projectile;
        Scale 0.18;
        RenderStyle "Translucent";
        Alpha 0.65;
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

// Doom gives the start item Pistol without following actor replacements.
// Swap only the exact vanilla pistol. Preserve starting Clip ammo and
// avoid altering player classes or other weapon mods.
class TTABubbletronStarter : EventHandler
{
    override void WorldTick()
    {
        for (int i=0; i<MAXPLAYERS; i++)
        {
            if (!playeringame[i]) continue;
            let pawn = players[i].mo;
            if (!pawn || pawn.health<=0) continue;
            let old = Pistol(pawn.FindInventory("Pistol"));
            if (!old) continue;

            let fresh = TTABubbletron(pawn.FindInventory("TTABubbletron"));
            let previousPending = players[i].PendingWeapon;
            bool wasReady = players[i].ReadyWeapon == old;
            bool wasPending = previousPending == old;
            if (!fresh)
            {
                fresh = TTABubbletron(Actor.Spawn("TTABubbletron", pawn.pos, NO_REPLACE));
                if (!fresh) continue;
                fresh.AmmoGive1 = 0;
                fresh.AmmoGive2 = 0;
                fresh.bIgnoreSkill = true;
                fresh.bDropped = true;
                bool success;
                Actor receiver;
                [success, receiver] = fresh.CallTryPickup(pawn);
                if (!success || receiver != pawn)
                {
                    if (fresh) fresh.Destroy();
                    continue;
                }
                fresh = TTABubbletron(pawn.FindInventory("TTABubbletron"));
                if (!fresh) continue;
            }
            if (wasReady)
            {
                // Hand off the current PSprite before destroying the old weapon.
                players[i].ReadyWeapon = fresh;
                players[i].PendingWeapon = WP_NOCHANGE;
                players[i].SetPsprite(PSP_FLASH, null);
                players[i].SetPsprite(PSP_WEAPON, fresh.FindState("Select"), true);
            }
            else if (wasPending)
            {
                players[i].PendingWeapon = fresh;
            }
            else
            {
                players[i].PendingWeapon = previousPending;
            }
            old.Destroy();
        }
    }
}
