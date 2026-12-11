#!/bin/bash
export GIT_MERGE_AUTOEDIT=no

# Exit immediately if a command exits with a non-zero status.
set -e
MAIN_BRANCH="main"

echo "--- Starting Application Update ---"

# Optional: Navigate to your project directory if the script isn't run from there
# cd /path/to/your/project || { echo "Failed to change directory"; exit 1; }

echo "[1/7] Checking out deployment branch '$MAIN_BRANCH'..."
sudo git checkout "$MAIN_BRANCH"

echo "[2/7] Pulling latest changes from Git repository (origin $MAIN_BRANCH)..."
sudo git pull origin "$MAIN_BRANCH"

echo "[3/7] Installing dependencies from the lockfile..."
# Without this step a dependency bump only lands in package.json/lockfile and
# the build keeps using the old node_modules.
sudo env "PATH=$PATH" pnpm install --frozen-lockfile --config.confirmModulesPurge=false

echo "[4/7] Removing previous build directory (.next)..."
# Use -f to force removal without prompts and ignore if it doesn't exist
sudo rm -rf .next

echo "[5/7] Building the application..."
sudo env "PATH=$PATH" pnpm build

echo "[6/7] Restarting PM2 process 'uk-topfinanzas-com'..."
# uk-topfinanzas-com runs under root's PM2 daemon; juanjaramillo's has no processes.
sudo pm2 restart uk-topfinanzas-com

echo "[7/7] Saving current PM2 process list..."
sudo pm2 save

# Note: 'sudo pm2 startup' is typically a one-time setup command
# to ensure pm2 resurrects processes on server reboot.
# It's usually not needed in a regular deployment script.

echo "--- Application Update Finished Successfully ---"

exit 0
