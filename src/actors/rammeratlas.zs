// Directional Rammer atlas (tools/rammer_shadows.py)
class TAARammerAtlasShade : TAAAtlasShade
{
    override double AtlasExtent() { return 1.0; }
    override class<Actor> AtlasPeerClass() { return "TAARammerAtlasShade"; }
    override int ShaderPoseIndex()
    {
        if (master.sprite == GetSpriteIndex('S3DI')) {
            switch (master.frame) {
                case 0: return 0;
                case 1: return 1;
                case 2: return 2;
                case 3: return 3;
            }
        }
        if (master.sprite == GetSpriteIndex('S3DA')) {
            switch (master.frame) {
                case 0: return 4;
                case 1: return 5;
                case 2: return 6;
                case 3: return 7;
                case 4: return 8;
                case 5: return 9;
                case 6: return 10;
                case 7: return 11;
            }
        }
        if (master.sprite == GetSpriteIndex('S3DP')) {
            switch (master.frame) {
                case 0: return 12;
                case 1: return 13;
            }
        }
        if (master.sprite == GetSpriteIndex('S3DD')) {
            switch (master.frame) {
                case 0: return 14;
                case 1: return 15;
                case 2: return 16;
                case 3: return 17;
                case 4: return 18;
                case 5: return 19;
                case 6: return 20;
                case 7: return 21;
            }
        }
        if (master.sprite == GetSpriteIndex('RAML')) {
            switch (master.frame) {
                case 0: return 22;
                case 1: return 23;
                case 2: return 24;
                case 3: return 25;
                case 4: return 26;
            }
        }
        if (master.sprite == GetSpriteIndex('RAMR')) {
            switch (master.frame) {
                case 0: return 27;
                case 1: return 28;
                case 2: return 29;
                case 3: return 30;
                case 4: return 31;
                case 5: return 32;
                case 6: return 33;
                case 7: return 34;
                case 8: return 35;
                case 9: return 36;
                case 10: return 37;
                case 11: return 38;
                case 12: return 39;
                case 13: return 40;
                case 14: return 41;
                case 15: return 42;
            }
        }
        if (master.sprite == GetSpriteIndex('RAMV')) {
            switch (master.frame) {
                case 0: return 27;
                case 1: return 28;
                case 2: return 29;
                case 3: return 30;
                case 4: return 31;
                case 5: return 32;
                case 6: return 33;
                case 7: return 34;
                case 8: return 35;
                case 9: return 36;
                case 10: return 37;
                case 11: return 38;
                case 12: return 39;
                case 13: return 40;
                case 14: return 41;
                case 15: return 42;
            }
        }
        if (master.sprite == GetSpriteIndex('RMWA')) {
            switch (master.frame) {
                case 0: return 43;
                case 1: return 44;
                case 2: return 45;
                case 3: return 46;
                case 4: return 47;
                case 5: return 48;
                case 6: return 49;
                case 7: return 50;
                case 8: return 51;
                case 9: return 52;
                case 10: return 53;
                case 11: return 54;
                case 12: return 55;
                case 13: return 56;
                case 14: return 57;
                case 15: return 58;
            }
        }
        if (master.sprite == GetSpriteIndex('RMWB')) {
            switch (master.frame) {
                case 0: return 59;
                case 1: return 60;
                case 2: return 61;
                case 3: return 62;
                case 4: return 63;
                case 5: return 64;
                case 6: return 65;
                case 7: return 66;
                case 8: return 67;
                case 9: return 68;
                case 10: return 69;
                case 11: return 70;
                case 12: return 71;
                case 13: return 72;
                case 14: return 73;
                case 15: return 74;
            }
        }
        if (master.sprite == GetSpriteIndex('RMDV')) {
            switch (master.frame) {
                case 0: return 75;
                case 1: return 76;
                case 2: return 77;
                case 3: return 78;
                case 4: return 79;
                case 5: return 80;
                case 6: return 81;
                case 7: return 82;
                case 8: return 83;
                case 9: return 84;
                case 10: return 85;
            }
        }
        if (master.sprite == GetSpriteIndex('RMVX')) {
            switch (master.frame) {
                case 0: return 75;
                case 1: return 76;
                case 2: return 77;
                case 3: return 78;
                case 4: return 79;
                case 5: return 80;
                case 6: return 81;
                case 7: return 82;
                case 8: return 83;
                case 9: return 84;
                case 10: return 85;
            }
        }
        if (master.sprite == GetSpriteIndex('RMUP')) {
            switch (master.frame) {
                case 0: return 86;
                case 1: return 87;
                case 2: return 88;
                case 3: return 89;
                case 4: return 90;
                case 5: return 91;
                case 6: return 92;
                case 7: return 93;
                case 8: return 94;
                case 9: return 95;
                case 10: return 96;
                case 11: return 97;
                case 12: return 98;
                case 13: return 99;
                case 14: return 100;
                case 15: return 101;
                case 16: return 102;
                case 17: return 103;
                case 18: return 104;
                case 19: return 105;
                case 20: return 106;
                case 21: return 107;
            }
        }
        if (master.sprite == GetSpriteIndex('RMFL')) {
            switch (master.frame) {
                case 0: return 108;
                case 1: return 109;
                case 2: return 110;
                case 3: return 111;
                case 4: return 112;
                case 5: return 113;
                case 6: return 114;
                case 7: return 115;
                case 8: return 116;
                case 9: return 117;
                case 10: return 118;
                case 11: return 119;
                case 12: return 120;
                case 13: return 121;
                case 14: return 122;
            }
        }
        if (master.sprite == GetSpriteIndex('RMVF')) {
            switch (master.frame) {
                case 0: return 108;
                case 1: return 109;
                case 2: return 110;
                case 3: return 111;
                case 4: return 112;
                case 5: return 113;
                case 6: return 114;
                case 7: return 115;
                case 8: return 116;
                case 9: return 117;
                case 10: return 118;
                case 11: return 119;
                case 12: return 120;
                case 13: return 121;
                case 14: return 122;
            }
        }
        if (master.sprite == GetSpriteIndex('RMRL')) {
            switch (master.frame) {
                case 0: return 123;
                case 1: return 124;
                case 2: return 125;
                case 3: return 126;
                case 4: return 127;
                case 5: return 128;
                case 6: return 129;
                case 7: return 130;
                case 8: return 131;
                case 9: return 132;
                case 10: return 133;
                case 11: return 134;
                case 12: return 135;
                case 13: return 136;
                case 14: return 137;
            }
        }
        if (master.sprite == GetSpriteIndex('RMVR')) {
            switch (master.frame) {
                case 0: return 123;
                case 1: return 124;
                case 2: return 125;
                case 3: return 126;
                case 4: return 127;
                case 5: return 128;
                case 6: return 129;
                case 7: return 130;
                case 8: return 131;
                case 9: return 132;
                case 10: return 133;
                case 11: return 134;
                case 12: return 135;
                case 13: return 136;
                case 14: return 137;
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
            case 13: return SetStateLabel("ShaderPage13");
            case 14: return SetStateLabel("ShaderPage14");
            case 15: return SetStateLabel("ShaderPage15");
        }
        return false;
    }
    States
    {
    ShaderPage0: U000 AB -1; Stop;
    ShaderPage1: U001 AB -1; Stop;
    ShaderPage2: U002 AB -1; Stop;
    ShaderPage3: U003 AB -1; Stop;
    ShaderPage4: U004 AB -1; Stop;
    ShaderPage5: U005 AB -1; Stop;
    ShaderPage6: U006 AB -1; Stop;
    ShaderPage7: U007 AB -1; Stop;
    ShaderPage8: U008 AB -1; Stop;
    ShaderPage9: U009 AB -1; Stop;
    ShaderPage10: U010 AB -1; Stop;
    ShaderPage11: U011 AB -1; Stop;
    ShaderPage12: U012 AB -1; Stop;
    ShaderPage13: U013 AB -1; Stop;
    ShaderPage14: U014 AB -1; Stop;
    ShaderPage15: U015 AB -1; Stop;
    }
}
