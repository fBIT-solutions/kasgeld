#!/bin/bash

# Install dependencies for the devcontainer
echo "Installing dependencies for the devcontainer..."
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
echo ".................... Done"

if [[ -x "$(command -v node)" ]]; then
    echo "Node.js is installed."
    echo "Installing Global Node.js and npm packages..."
    npm install -g vercel@latest mongosh
    echo ".................... Done"
    echo "Installing project packages..."
    if [ -f "webapp" ]; then
        cd webapp
    fi
     npm install
    echo ".................... Done"
fi

if [[ -x "$(command -v python3)" ]]; then
    echo "Python3 is installed."
    echo "Installing Python packages..."
    pip install --upgrade pip
    pip install virtualenv homeassistant-cli uv 
    echo ".................... Done"
    echo "Installing project packages..."
    pip install -r requirements.txt
    echo ".................... Done"
fi


echo "Installing Google Cloud CLI (gcloud)...."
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
echo ".................... Done"


echo "Setting up Git...."
git config --global user.name "Jo-anB"
git config --global user.email "j.n.balker@outlook.com"
git config --global init.defaultBranch main
git config --global core.autocrlf input
echo ".................... Done"

