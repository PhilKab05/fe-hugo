#!/usr/bin/env bash
set -euo pipefail

# Vérifie qu'on est bien à la racine d'un dépôt Git et d'un projet Hugo
if [ ! -f "hugo.toml" ] && [ ! -d "config" ]; then
  echo "Erreur : lance ce script depuis la racine du projet Hugo." >&2
  exit 1
fi

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "Erreur : ce répertoire n'est pas un dépôt Git." >&2
  exit 1
fi

# Vérifie qu'il y a des modifications à déployer
if [ -z "$(git status --porcelain)" ]; then
  echo "Aucune modification détectée dans le dépôt."
  exit 0
fi

echo "=== 1. Compilation de vérification Hugo ==="
rm -rf public
hugo --gc --minify
rm -rf public

echo ""
echo "=== 2. Préparation du commit Git ==="
git status -s
echo ""
read -r -p "Libellé du commit (git commit -m) : " commit_msg

if [ -z "${commit_msg// }" ]; then
  echo "Erreur : le libellé du commit ne peut pas être vide. Opération annulée." >&2
  exit 1
fi

echo ""
echo "=== 3. Commit et push vers GitHub ==="
git add -A
git commit -m "$commit_msg"
git push

echo ""
echo "Terminé. GitHub Actions va lancer le déploiement sur GitHub Pages."
