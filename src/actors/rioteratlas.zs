// Directional Rioter atlas (tools/rammer_shadows.py)
class TAARioterAtlasShade : TAAAtlasShade
{
    override double AtlasExtent() { return 1.16; }
    override class<Actor> AtlasPeerClass() { return "TAARioterAtlasShade"; }
    override int ShaderPoseIndex()
    {
        if (master.sprite == GetSpriteIndex('CQID')) {
            switch (master.frame) {
                case 0: return 0;
                case 1: return 1;
                case 2: return 2;
                case 3: return 3;
                case 4: return 4;
                case 5: return 5;
            }
        }
        if (master.sprite == GetSpriteIndex('CQWA')) {
            switch (master.frame) {
                case 0: return 6;
                case 1: return 7;
                case 2: return 8;
                case 3: return 9;
                case 4: return 10;
                case 5: return 11;
                case 6: return 12;
                case 7: return 13;
                case 8: return 14;
                case 9: return 15;
                case 10: return 16;
                case 11: return 17;
                case 12: return 18;
                case 13: return 19;
                case 14: return 20;
                case 15: return 21;
                case 16: return 22;
                case 17: return 23;
                case 18: return 24;
            }
        }
        if (master.sprite == GetSpriteIndex('CQWB')) {
            switch (master.frame) {
                case 0: return 25;
                case 1: return 26;
                case 2: return 27;
                case 3: return 28;
                case 4: return 29;
                case 5: return 30;
                case 6: return 31;
                case 7: return 32;
                case 8: return 33;
                case 9: return 34;
                case 10: return 35;
                case 11: return 36;
                case 12: return 37;
                case 13: return 38;
                case 14: return 39;
                case 15: return 40;
                case 16: return 41;
                case 17: return 42;
                case 18: return 43;
            }
        }
        if (master.sprite == GetSpriteIndex('CQIN')) {
            switch (master.frame) {
                case 0: return 44;
                case 1: return 45;
                case 2: return 46;
                case 3: return 47;
                case 4: return 48;
                case 5: return 49;
                case 6: return 50;
                case 7: return 51;
                case 8: return 52;
                case 9: return 53;
                case 10: return 54;
                case 11: return 55;
            }
        }
        if (master.sprite == GetSpriteIndex('CQVO')) {
            switch (master.frame) {
                case 0: return 56;
                case 1: return 57;
                case 2: return 58;
                case 3: return 59;
                case 4: return 60;
                case 5: return 61;
                case 6: return 62;
                case 7: return 63;
                case 8: return 64;
                case 9: return 65;
                case 10: return 66;
                case 11: return 67;
                case 12: return 68;
                case 13: return 69;
                case 14: return 70;
                case 15: return 71;
                case 16: return 72;
                case 17: return 73;
                case 18: return 74;
                case 19: return 75;
                case 20: return 76;
                case 21: return 77;
                case 22: return 78;
            }
        }
        if (master.sprite == GetSpriteIndex('CQEX')) {
            switch (master.frame) {
                case 0: return 79;
                case 1: return 80;
                case 2: return 81;
                case 3: return 82;
                case 4: return 83;
                case 5: return 84;
                case 6: return 85;
                case 7: return 86;
                case 8: return 87;
            }
        }
        if (master.sprite == GetSpriteIndex('CQPU')) {
            switch (master.frame) {
                case 0: return 88;
                case 1: return 89;
                case 2: return 90;
                case 3: return 91;
                case 4: return 92;
                case 5: return 93;
                case 6: return 94;
                case 7: return 95;
                case 8: return 96;
                case 9: return 97;
                case 10: return 98;
                case 11: return 99;
                case 12: return 100;
                case 13: return 101;
                case 14: return 102;
                case 15: return 103;
                case 16: return 104;
                case 17: return 105;
                case 18: return 106;
                case 19: return 107;
                case 20: return 108;
                case 21: return 109;
                case 22: return 110;
                case 23: return 111;
                case 24: return 112;
            }
        }
        if (master.sprite == GetSpriteIndex('CQKI')) {
            switch (master.frame) {
                case 0: return 113;
                case 1: return 114;
                case 2: return 115;
                case 3: return 116;
                case 4: return 117;
                case 5: return 118;
                case 6: return 119;
                case 7: return 120;
                case 8: return 121;
                case 9: return 122;
                case 10: return 123;
                case 11: return 124;
                case 12: return 125;
                case 13: return 126;
                case 14: return 127;
                case 15: return 128;
                case 16: return 129;
                case 17: return 130;
                case 18: return 131;
                case 19: return 132;
                case 20: return 133;
                case 21: return 134;
                case 22: return 135;
                case 23: return 136;
                case 24: return 137;
            }
        }
        if (master.sprite == GetSpriteIndex('CQPN')) {
            switch (master.frame) {
                case 0: return 138;
                case 1: return 139;
                case 2: return 140;
            }
        }
        if (master.sprite == GetSpriteIndex('CQDA')) {
            switch (master.frame) {
                case 0: return 141;
                case 1: return 142;
                case 2: return 143;
                case 3: return 144;
                case 4: return 145;
                case 5: return 146;
                case 6: return 147;
                case 7: return 148;
                case 8: return 149;
                case 9: return 150;
                case 10: return 151;
                case 11: return 152;
                case 12: return 153;
                case 13: return 154;
                case 14: return 155;
                case 15: return 156;
                case 16: return 157;
            }
        }
        if (master.sprite == GetSpriteIndex('CQDB')) {
            switch (master.frame) {
                case 0: return 158;
                case 1: return 159;
                case 2: return 160;
                case 3: return 161;
                case 4: return 162;
                case 5: return 163;
                case 6: return 164;
                case 7: return 165;
                case 8: return 166;
                case 9: return 167;
                case 10: return 168;
                case 11: return 169;
                case 12: return 170;
                case 13: return 171;
                case 14: return 172;
                case 15: return 173;
                case 16: return 174;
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
            case 16: return SetStateLabel("ShaderPage16");
            case 17: return SetStateLabel("ShaderPage17");
            case 18: return SetStateLabel("ShaderPage18");
            case 19: return SetStateLabel("ShaderPage19");
        }
        return false;
    }
    States
    {
    ShaderPage0: L000 AB -1; Stop;
    ShaderPage1: L001 AB -1; Stop;
    ShaderPage2: L002 AB -1; Stop;
    ShaderPage3: L003 AB -1; Stop;
    ShaderPage4: L004 AB -1; Stop;
    ShaderPage5: L005 AB -1; Stop;
    ShaderPage6: L006 AB -1; Stop;
    ShaderPage7: L007 AB -1; Stop;
    ShaderPage8: L008 AB -1; Stop;
    ShaderPage9: L009 AB -1; Stop;
    ShaderPage10: L010 AB -1; Stop;
    ShaderPage11: L011 AB -1; Stop;
    ShaderPage12: L012 AB -1; Stop;
    ShaderPage13: L013 AB -1; Stop;
    ShaderPage14: L014 AB -1; Stop;
    ShaderPage15: L015 AB -1; Stop;
    ShaderPage16: L016 AB -1; Stop;
    ShaderPage17: L017 AB -1; Stop;
    ShaderPage18: L018 AB -1; Stop;
    ShaderPage19: L019 AB -1; Stop;
    }
}
