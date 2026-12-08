#!/bin/bash

# Install dependencies for the devcontainer
echo "=== 1. Installing dependencies for the devcontainer ==="
# Update package lists
sudo apt-get update

sudo apt-get install -y \
    curl \
    git \
    jq \
    unzip \
    zip \
    ripgrep \
    fzf \
    ca-certificates \
    wget \
    build-essential \
    libssl-dev \
    libffi-dev 
echo -e ".................... Done\n\n"

echo "=== 2. Installing Platform Tools for the devcontainer ==="
if [[ -x "$(command -v node)" ]]; then
    echo "Node.js is installed."
    echo "Installing Global Node.js and npm packages..."
    PKG_LIST=("vercel" "mongosh")
    for pkg in "${PKG_LIST[@]}"; do
        if ! npm list -g --depth=0 | grep -q "$pkg@"; then
            echo "Installing $pkg..."
            npm install -g "$pkg@latest"
        else
            echo "$pkg is already installed."
        fi
    done
    echo -e ".................... Done\n\n"
    echo "Installing project packages..."
    if [ -f "webapp/package.json" ]; then
        cd webapp
    fi
     npm install
    echo -e ".................... Done\n\n"
fi

if [[ -x "$(command -v pip)" ]]; then
    echo "Python3 is installed."
    echo "Installing Python packages..."
    pip install --upgrade pip
    PKG_LIST=("virtualenv" "homeassistant-cli" "uv")
    for pkg in "${PKG_LIST[@]}"; do
        if ! pip show "$pkg" >/dev/null 2>&1; then
            echo "Installing $pkg..."
            pip install "$pkg"
        else
            echo "$pkg is already installed."
        fi
    done
    echo -e ".................... Done\n\n"
    echo "Installing project packages..."
    find . -name "requirements.txt" -exec pip install -r {} \;
    echo -e ".................... Done\n\n"
fi

echo "=== 3. GitHub CLI (gh) ==="
if ! command -v gh >/dev/null 2>&1; then
  (type -p wget >/dev/null || (sudo apt update && sudo apt install wget -y)) \
	&& sudo mkdir -p -m 755 /etc/apt/keyrings \
	&& out=$(mktemp) && wget -nv -O$out https://cli.github.com/packages/githubcli-archive-keyring.gpg \
	&& cat $out | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg > /dev/null \
	&& sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg \
	&& sudo mkdir -p -m 755 /etc/apt/sources.list.d \
	&& echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null \
	&& sudo apt update \
	&& sudo apt install gh -y
fi
echo -e ".................... Done\n\n"

echo "=== 4. Google Cloud CLI (gcloud) ==="
if ! command -v gcloud >/dev/null 2>&1; then
  sudo install -d -m 0755 /usr/share/keyrings
  curl -fsSL https://packages.cloud.google.com/apt/doc/apt-key.gpg \
    | sudo gpg --dearmor --yes -o /usr/share/keyrings/cloud.google.gpg
  sudo chmod a+r /usr/share/keyrings/cloud.google.gpg
  printf 'deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main\n' \
    | sudo tee /etc/apt/sources.list.d/google-cloud-sdk.list >/dev/null
  sudo apt-get update
  sudo apt-get install -y google-cloud-cli
fi
echo -e ".................... Done\n\n"


echo "=== 5. Setting up Git ==="
CONFIG_OPTIONS=(
  "user.name":"Jo-anB"
  "user.email":"j.n.balker@outlook.com"
  "init.defaultBranch":"main"
  "core.autocrlf":"input"
)
for option in "${CONFIG_OPTIONS[@]}"; do
  key="${option%%:*}"
  value="${option#*:}"
  if ! git config get "$key" | grep -q "^$value$"; then
    echo "Setting Git config: $key = $value"
    git config --global "$key" "$value"
  else
    echo "Git config $key is already set to $value"
  fi
done
echo -e ".................... Done\n\n"
