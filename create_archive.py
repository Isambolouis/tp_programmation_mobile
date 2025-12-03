#!/usr/bin/env python3
"""
Script pour zipper tous les fichiers et dossiers en respectant les règles du .gitignore.
"""

import os
import zipfile
import fnmatch
from pathlib import Path


def parse_gitignore(gitignore_path):
    """
    Parse le fichier .gitignore et retourne une liste de patterns à ignorer.
    """
    patterns = []
    if not os.path.exists(gitignore_path):
        return patterns

    with open(gitignore_path, 'r') as f:
        for line in f:
            line = line.strip()
            # Ignorer les lignes vides et les commentaires
            if line and not line.startswith('#'):
                patterns.append(line)

    return patterns


def should_ignore(file_path, patterns, root_dir):
    """
    Vérifie si un chemin doit être ignoré en fonction des patterns du .gitignore.
    """
    rel_path = os.path.relpath(file_path, root_dir)

    for pattern in patterns:
        # Gérer les patterns qui commencent par /
        if pattern.startswith('/'):
            pattern = pattern[1:]

        # Gérer les patterns qui se terminent par /
        is_dir_pattern = pattern.endswith('/')
        if is_dir_pattern:
            pattern = pattern[:-1]

        # Vérifier les correspondances
        if fnmatch.fnmatch(rel_path, pattern):
            return True

        if fnmatch.fnmatch(os.path.basename(rel_path), pattern):
            return True

        # Pour les patterns de répertoires (*.something/)
        if is_dir_pattern and os.path.isdir(file_path):
            if fnmatch.fnmatch(rel_path, pattern):
                return True

        # Gérer les patterns avec * pour les répertoires imbriqués (**/doc/api/)
        if '**' in pattern:
            pattern_parts = pattern.split('/')
            path_parts = rel_path.split(os.sep)

            # Chercher la correspondance
            for i in range(len(path_parts)):
                sub_pattern = '/'.join(pattern_parts).replace('**/', '')
                sub_path = '/'.join(path_parts[i:])
                if fnmatch.fnmatch(sub_path, sub_pattern):
                    return True

    return False


def create_zip(output_file='project.zip', root_dir='.'):
    """
    Crée une archive ZIP en respectant les patterns du .gitignore.
    """
    gitignore_path = os.path.join(root_dir, '.gitignore')
    patterns = parse_gitignore(gitignore_path)

    # Patterns supplémentaires à toujours ignorer
    patterns.extend([
        '*.zip',  # Ne pas inclure les fichiers zip
    ])

    print(f"📦 Création de l'archive: {output_file}")
    print(f"📁 Répertoire source: {os.path.abspath(root_dir)}")
    print(f"⚙️  Patterns du .gitignore à ignorer: {len(patterns)}")
    print()

    ignored_count = 0
    included_count = 0

    with zipfile.ZipFile(output_file, 'w', zipfile.ZIP_DEFLATED) as zipf:
        for root, dirs, files in os.walk(root_dir):
            # Filtrer les répertoires à ignorer
            dirs_to_remove = []
            for dir_name in dirs:
                dir_path = os.path.join(root, dir_name)
                if should_ignore(dir_path, patterns, root_dir):
                    dirs_to_remove.append(dir_name)
                    ignored_count += 1

            # Supprimer les répertoires ignorés de la liste pour éviter de les traverser
            for dir_name in dirs_to_remove:
                dirs.remove(dir_name)

            # Traiter les fichiers
            for file_name in files:
                file_path = os.path.join(root, file_name)

                if should_ignore(file_path, patterns, root_dir):
                    ignored_count += 1
                else:
                    arcname = os.path.relpath(file_path, root_dir)
                    zipf.write(file_path, arcname)
                    included_count += 1

    print(f"✅ Archive créée avec succès!")
    print(f"📄 Fichiers inclus: {included_count}")
    print(f"🚫 Fichiers/Dossiers ignorés: {ignored_count}")
    print(f"📦 Chemin du fichier: {os.path.abspath(output_file)}")


if __name__ == '__main__':
    import sys

    output_file = 'project.zip'
    root_dir = '.'

    # Gérer les arguments de la ligne de commande
    if len(sys.argv) > 1:
        output_file = sys.argv[1]
    if len(sys.argv) > 2:
        root_dir = sys.argv[2]

    try:
        create_zip(output_file, root_dir)
    except Exception as e:
        print(f"❌ Erreur: {e}")
        sys.exit(1)
