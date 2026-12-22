# Manual steps to create a new release (note to myself basically)

Run the docker container for kotofetch releases (if the image is missing, run `./build.sh` in the same folder first):
```bash
~/Documents/Dev/docker-containers/kotofetch-container/run.sh
```

Then do (**change the version**, and redo this in every new shell):
```bash
export NEW_VERSION="0.2.25"
export TAG="v$NEW_VERSION"
export AUR_DIR="/home/builder/Documents/Dev/kotofetch-aur"
```

### Pre-flight verification & Cargo bump
```bash
# Everything except the version bump must already be committed, pushed and green in CI
git status --short

# Verify CHANGELOG has your version entry
grep "^## ${TAG}$" CHANGELOG.md || echo "MISSING CHANGELOG ENTRY!"

# Test SSH access to GitHub and AUR
ssh -T git@github.com
ssh -T aur@aur.archlinux.org

# Bump version in Cargo.toml
sed -i "0,/^version = \".*\"/s//version = \"$NEW_VERSION\"/" Cargo.toml
``` 

### Build Check & Git Tagging (GitHub)
```bash
# Verify release build succeeds
cargo build --release

# Commit version bump and push tag
git add Cargo.toml Cargo.lock
git commit -m "chore: bump to $TAG"
git push
git tag -a "$TAG" -m "Release $TAG"
git push origin "$TAG"
```

Then wait for the GitHub **Release** workflow to complete successfully, and check that the release page lists its files. The AUR and Nix steps need them.

If the workflow fails **before the release is published**, commit and push the fix, then move the tag (re-running the old workflow would not pick up the fix):
```bash
git tag -d "$TAG"
git push origin ":refs/tags/$TAG"
git tag -a "$TAG" -m "Release $TAG"
git push origin "$TAG"
```
If the release is already published, make a new version instead.

### AUR Update (`makepkg`)

```bash
cd "$AUR_DIR"

# Update pkgver and pkgrel
sed -i "s/^pkgver=.*/pkgver=$NEW_VERSION/" PKGBUILD
sed -i "s/^pkgrel=.*/pkgrel=1/" PKGBUILD

# Calculate sha256 hash of published release tarball
TARBALL_URL="https://github.com/hxpe-dev/kotofetch/releases/download/${TAG}/kotofetch-${TAG}-x86_64-unknown-linux-gnu.tar.gz"
# If this prints DOWNLOAD FAILED, stop here: the release is not ready yet
curl -fsSL "$TARBALL_URL" -o /tmp/kotofetch.tar.gz || echo "DOWNLOAD FAILED!"
TARBALL_HASH=$(sha256sum /tmp/kotofetch.tar.gz | awk '{print $1}')
echo "Tarball Hash: $TARBALL_HASH"

# Update sha256sums in PKGBUILD using Python
python3 - "$TARBALL_HASH" <<'PYEOF'
import sys, re
hash = sys.argv[1]
with open('PKGBUILD', 'r') as f:
    content = f.read()
new_block = "sha256sums=(\n  '{}'\n  'SKIP'\n  'SKIP'\n)".format(hash)
content = re.sub(r'sha256sums=\(.*?\)', new_block, content, flags=re.DOTALL)
with open('PKGBUILD', 'w') as f:
    f.write(content)
PYEOF

# Verify build with Arch tools and update .SRCINFO
makepkg -C
makepkg --printsrcinfo > .SRCINFO

# Commit and push to AUR
git add PKGBUILD .SRCINFO
git commit -m "Update to $NEW_VERSION"
git push origin master
```

### Nix Update (`nix-build`)

If Nix says `file 'nixpkgs' was not found in the Nix search path`, run this first (and rebuild the image later):
```bash
export NIX_PATH=nixpkgs=https://nixos.org/channels/nixpkgs-unstable/nixexprs.tar.xz
```

```bash
cd /app

# 1. Prepare temporary testing directory
mkdir -p ~/nix-test
cp default.nix ~/nix-test/default.nix
cd ~/nix-test

# 2. Update version and reset hashes in default.nix
sed -i "s/version = \".*\"/version = \"$NEW_VERSION\"/" default.nix
sed -i 's/sha256 = ".*"/sha256 = ""/' default.nix
sed -i 's/cargoHash = ".*"/cargoHash = ""/' default.nix

# 3. Get the src hash (nix-build fails on purpose here and prints the correct hash)
SRC_HASH=$(nix-build default.nix 2>&1 | awk '/got:/{print $2}')
echo "Src hash: $SRC_HASH"
sed -i "s|sha256 = \"\"|sha256 = \"$SRC_HASH\"|" default.nix

# 4. Same thing for the cargo hash
CARGO_HASH=$(nix-build default.nix 2>&1 | awk '/got:/{print $2}')
echo "Cargo hash: $CARGO_HASH"
sed -i "s|cargoHash = \"\"|cargoHash = \"$CARGO_HASH\"|" default.nix

# 5. Verify the final build (must succeed and print the new version)
# If a hash above was empty, run `nix-build default.nix` alone to see the real error
nix-build default.nix
./result/bin/kotofetch --version

# 6. Copy updated default.nix back to main repo and commit
cp default.nix /app/default.nix
cd /app
git add default.nix
git commit -m "chore: nix bump to $TAG"
git push
```

Do not move the tag after this commit, it is normal that it comes after the release.
