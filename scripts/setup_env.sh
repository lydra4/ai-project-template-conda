#!/bin/bash

set -euo pipefail

set +u
eval "$(conda shell.bash hook)"
set -u

echo "🚀 Creating environment from env.yaml using conda"
conda env create -f env.yaml -y
echo "✅ Environment created."

ENV_NAME=$(awk '/^name:/ {print $2}' env.yaml)

echo "🔧 Activating environment: $ENV_NAME ..."
set +u
conda activate "$ENV_NAME"
set -u

echo "🔌 Installing VS Code extensions..."
bash "$(dirname "$0")/install_extensions.sh" || echo "⚠️  Extension install failed; continue and install them from the VS Code UI."

echo "🤖 Installing Claude Code CLI..."
if command -v claude &> /dev/null; then
    echo "  ✓ Claude Code already installed"
else
    curl -fsSL https://claude.ai/install.sh | bash \
        || echo "⚠️  Claude Code install failed; install it manually."
fi

echo "🧩 Installing the ai-project Claude plugin..."
export PATH="$HOME/.local/bin:$PATH"
if command -v claude &> /dev/null; then
    claude plugin marketplace add lydra4/ai-project-claude-plugin \
        || echo "  ℹ️  Marketplace already added or unreachable."
    claude plugin install ai-project@lydra4-plugins --scope project \
        || echo "⚠️  Plugin install failed; run: claude plugin install ai-project@lydra4-plugins --scope project"
else
    echo "⚠️  Claude Code not found; open a new terminal and re-run make setup."
fi

echo "🛠️ Setting up pre-commit..."
pre-commit install
echo "✅ Pre-commit setup completed."

if pre-commit run --all-files; then
    echo "✅ Pre-commit checks passed."
else
    echo "⚠️ Pre-commit checks failed; review the output above."
fi

echo "🧹 Cleaning conda & pip caches..."
conda clean -a -y
pip cache purge
pre-commit clean
echo "✨ Cleanup done."
