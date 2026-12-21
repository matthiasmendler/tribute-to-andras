# Linux Mint setup

Download `tribute-to-andras.zip` to Downloads. Install Git, unzip and Python if needed. These commands work in Bash and fish.

```sh
sudo apt update
sudo apt install -y git unzip python3
mkdir -p ~/Projects
mkdir ~/Projects/tribute-to-andras && cd ~/Projects/tribute-to-andras && unzip -q ~/Downloads/tribute-to-andras.zip
```

The archive has its files at the root. If you already have an empty clone, unzip directly in it and skip git init. If your browser uses another download folder, adjust the path. Check Git identity with `git config user.name` and `git config user.email`. Set missing values with `git config user.name "Your name"` and `git config user.email "your email"` after initializing.

```sh
cd ~/Projects/tribute-to-andras
git init -b main
python3 build.py && python3 tools/check.py
git add .
git status --short | head -40
git commit -m "Start Tribute to Andras with Rioter, Swarmer and Sorcerer"
```

For a new remote, create an empty private repository without a generated README, licence or gitignore. Copy its clone URL. Skip the remote add if you used a clone.

```sh
bash -c 'read -rp "Paste empty repository URL: " url && git remote add origin "$url"'
git push -u origin main
```

The pack uses normal Git binary storage. The largest model is about 54 MiB. Check the host's limits if it rejects large files. The generated PK3, game IWAD and local test WADs are ignored. No Git history or remote credentials are bundled.

## Subsequent builds

```sh
cd ~/Projects/tribute-to-andras
python3 build.py && python3 tools/check.py
uzdoom -iwad doom2.wad -file dist/Tribute-to-Andras.pk3 +gl_precache 1 +gl_lights 1 +map MAP01
```

## In-game checks

1. Test each summon from the README in an open room. Check the actor names and stand within a Rioter wave with both allies between you. Look for retaliation and verify the wave still triggers both combinations.
2. Strafe at a steady speed past a Swarmer in a tall room, then change direction just after release. Compare the blast locations. Repeat with an active shout across the flight path.
3. Watch a Sorcerer fire through a shout from the side. Check the green entry, moving turquoise ripples and four spinning arms. Interrupt the cast and check that all light actors disappear.
