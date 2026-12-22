// Directional Sorcerer atlas (tools/rammer_shadows.py)
class TAASorcererAtlasShade : TAAAtlasShade
{
    override double AtlasExtent() { return 1.34; }
    override class<Actor> AtlasPeerClass() { return "TAASorcererAtlasShade"; }
    override int ShaderPoseIndex()
    {
        if (master.sprite == GetSpriteIndex('VJID')) {
            switch (master.frame) {
                case 0: return 0;
                case 1: return 1;
                case 2: return 2;
                case 3: return 3;
                case 4: return 4;
                case 5: return 5;
                case 6: return 6;
                case 7: return 7;
                case 8: return 8;
                case 9: return 9;
                case 10: return 10;
                case 11: return 11;
                case 12: return 12;
                case 13: return 13;
                case 14: return 14;
                case 15: return 15;
                case 16: return 16;
                case 17: return 17;
                case 18: return 18;
                case 19: return 19;
                case 20: return 20;
            }
        }
        if (master.sprite == GetSpriteIndex('VJWK')) {
            switch (master.frame) {
                case 0: return 21;
                case 1: return 22;
                case 2: return 23;
                case 3: return 24;
                case 4: return 25;
                case 5: return 26;
                case 6: return 27;
                case 7: return 28;
                case 8: return 29;
                case 9: return 30;
                case 10: return 31;
                case 11: return 32;
                case 12: return 33;
                case 13: return 34;
                case 14: return 35;
                case 15: return 36;
                case 16: return 37;
                case 17: return 38;
            }
        }
        if (master.sprite == GetSpriteIndex('VJCH')) {
            switch (master.frame) {
                case 0: return 39;
                case 1: return 40;
                case 2: return 41;
                case 3: return 42;
                case 4: return 43;
                case 5: return 44;
                case 6: return 45;
                case 7: return 46;
                case 8: return 47;
            }
        }
        if (master.sprite == GetSpriteIndex('VJBM')) {
            switch (master.frame) {
                case 0: return 48;
                case 1: return 49;
                case 2: return 50;
                case 3: return 51;
                case 4: return 52;
                case 5: return 53;
                case 6: return 54;
                case 7: return 55;
                case 8: return 56;
                case 9: return 57;
                case 10: return 58;
                case 11: return 59;
                case 12: return 60;
                case 13: return 61;
            }
        }
        if (master.sprite == GetSpriteIndex('VJEN')) {
            switch (master.frame) {
                case 0: return 62;
                case 1: return 63;
                case 2: return 64;
                case 3: return 65;
                case 4: return 66;
                case 5: return 67;
                case 6: return 68;
            }
        }
        if (master.sprite == GetSpriteIndex('VJKK')) {
            switch (master.frame) {
                case 0: return 69;
                case 1: return 70;
                case 2: return 71;
                case 3: return 72;
                case 4: return 73;
                case 5: return 74;
                case 6: return 75;
                case 7: return 76;
                case 8: return 77;
                case 9: return 78;
                case 10: return 79;
                case 11: return 80;
                case 12: return 81;
                case 13: return 82;
                case 14: return 83;
                case 15: return 84;
                case 16: return 85;
                case 17: return 86;
            }
        }
        if (master.sprite == GetSpriteIndex('VJPN')) {
            switch (master.frame) {
                case 0: return 87;
                case 1: return 88;
                case 2: return 89;
            }
        }
        if (master.sprite == GetSpriteIndex('VJDE')) {
            switch (master.frame) {
                case 0: return 90;
                case 1: return 91;
                case 2: return 92;
                case 3: return 93;
                case 4: return 94;
                case 5: return 95;
                case 6: return 96;
                case 7: return 97;
                case 8: return 98;
                case 9: return 99;
                case 10: return 100;
                case 11: return 101;
                case 12: return 102;
                case 13: return 103;
                case 14: return 104;
                case 15: return 105;
                case 16: return 106;
                case 17: return 107;
                case 18: return 108;
                case 19: return 109;
                case 20: return 110;
                case 21: return 111;
                case 22: return 112;
                case 23: return 113;
            }
        }
        return -1;
    }

    override bool SelectShaderPage(int page)
    {
        switch (page) {
            case 0: return SetStateLabel("ShaderPage0");
            case 1: return SetStateLabel("ShaderPage1");
            case 2: return SetStateLabel("ShaderPage2");
            case 3: return SetStateLabel("ShaderPage3");
            case 4: return SetStateLabel("ShaderPage4");
            case 5: return SetStateLabel("ShaderPage5");
            case 6: return SetStateLabel("ShaderPage6");
            case 7: return SetStateLabel("ShaderPage7");
            case 8: return SetStateLabel("ShaderPage8");
            case 9: return SetStateLabel("ShaderPage9");
            case 10: return SetStateLabel("ShaderPage10");
            case 11: return SetStateLabel("ShaderPage11");
            case 12: return SetStateLabel("ShaderPage12");
        }
        return false;
    }
    States
    {
    ShaderPage0: N000 AB -1; Stop;
    ShaderPage1: N001 AB -1; Stop;
    ShaderPage2: N002 AB -1; Stop;
    ShaderPage3: N003 AB -1; Stop;
    ShaderPage4: N004 AB -1; Stop;
    ShaderPage5: N005 AB -1; Stop;
    ShaderPage6: N006 AB -1; Stop;
    ShaderPage7: N007 AB -1; Stop;
    ShaderPage8: N008 AB -1; Stop;
    ShaderPage9: N009 AB -1; Stop;
    ShaderPage10: N010 AB -1; Stop;
    ShaderPage11: N011 AB -1; Stop;
    ShaderPage12: N012 AB -1; Stop;
    }
}
