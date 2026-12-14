"""E14-1: textos do backup geral de perfis (ADR-074) e limpeza L2.

Rodar da raiz do projeto: python3 tools/e14_1_arb.py
Saída esperada em cada arquivo: "+11 chaves, -2 chaves" na 1ª vez e
"+0 chaves, -0 chaves" na 2ª. Acrescenta no fim e apaga duas chaves sem uso.
"""

import json
import pathlib
import re
import sys

# chave -> (pt, es, en)
TEXTS = {
    "backupMenu": (
        "Backup de todos os perfis",
        "Copia de seguridad de todos los perfiles",
        "Back up all profiles",
    ),
    "backupBody": (
        "{count, plural, =1{O arquivo terá o nome do perfil e as pranchas dele.} "
        "other{O arquivo terá os nomes dos {count} perfis e as pranchas de cada um.}} "
        "Ele não tem senha: guarde em local seguro. Para restaurar, use “Importar pranchas”.",
        "{count, plural, =1{El archivo tendrá el nombre del perfil y sus tableros.} "
        "other{El archivo tendrá los nombres de los {count} perfiles y los tableros de cada uno.}} "
        "No tiene contraseña: guárdalo en un lugar seguro. Para restaurar, usa “Importar tableros”.",
        "{count, plural, =1{The file will have the profile’s name and its boards.} "
        "other{The file will have the names of the {count} profiles and each one’s boards.}} "
        "It has no password: keep it somewhere safe. To restore it, use “Import boards”.",
    ),
    "backupPhotos": (
        "{count, plural, =1{Há 1 foto própria. Sem ela, o card volta só com o texto e o pictograma.} "
        "other{Há {count} fotos próprias. Sem elas, os cards voltam só com o texto e o pictograma.}}",
        "{count, plural, =1{Hay 1 foto propia. Sin ella, la tarjeta vuelve solo con el texto y el pictograma.} "
        "other{Hay {count} fotos propias. Sin ellas, las tarjetas vuelven solo con el texto y el pictograma.}}",
        "{count, plural, =1{There is 1 photo of your own. Without it, the card comes back with only the text and pictogram.} "
        "other{There are {count} photos of your own. Without them, the cards come back with only the text and pictogram.}}",
    ),
    "backupSave": ("Salvar backup", "Guardar copia", "Save backup"),
    "backupTooLargeBody": (
        "Com as fotos, o backup passa do limite de tamanho. Sem elas, os cards voltam só com o texto e o pictograma.",
        "Con las fotos, la copia supera el límite de tamaño. Sin ellas, las tarjetas vuelven solo con el texto y el pictograma.",
        "With the photos, the backup is over the size limit. Without them, the cards come back with only the text and pictogram.",
    ),
    "backupSaved": (
        "{count, plural, =1{Backup salvo com 1 perfil.} other{Backup salvo com {count} perfis.}}",
        "{count, plural, =1{Copia guardada con 1 perfil.} other{Copia guardada con {count} perfiles.}}",
        "{count, plural, =1{Backup saved with 1 profile.} other{Backup saved with {count} profiles.}}",
    ),
    "backupRestoreTitle": (
        "Restaurar backup?",
        "¿Restaurar la copia?",
        "Restore backup?",
    ),
    "backupRestoreBody": (
        "{count, plural, =1{Este arquivo tem 1 perfil.} other{Este arquivo tem {count} perfis.}} "
        "Os perfis e as pranchas serão acrescentados. Nada do que já está neste aparelho é apagado.",
        "{count, plural, =1{Este archivo tiene 1 perfil.} other{Este archivo tiene {count} perfiles.}} "
        "Los perfiles y los tableros se añadirán. No se borra nada de lo que ya está en este dispositivo.",
        "{count, plural, =1{This file has 1 profile.} other{This file has {count} profiles.}} "
        "The profiles and boards will be added. Nothing already on this device is deleted.",
    ),
    "backupRestore": ("Restaurar", "Restaurar", "Restore"),
    "backupRestoring": (
        "Restaurando o backup…",
        "Restaurando la copia…",
        "Restoring the backup…",
    ),
    "backupRestored": (
        "{count, plural, =1{1 perfil restaurado.} other{{count} perfis restaurados.}}",
        "{count, plural, =1{1 perfil restaurado.} other{{count} perfiles restaurados.}}",
        "{count, plural, =1{1 profile restored.} other{{count} profiles restored.}}",
    ),
}

# Chaves com o parâmetro `count` (a declaração fica no pt, o modelo).
WITH_COUNT = (
    "backupBody",
    "backupPhotos",
    "backupSaved",
    "backupRestoreBody",
    "backupRestored",
)

# Sem uso desde a E8-4 e a E9-2.
UNUSED = ("boardFilesHelp", "cardSymbolSectionTitle")

LANGUAGES = ("pt", "es", "en")


def find_arb(language: str) -> pathlib.Path:
    found = sorted(pathlib.Path("lib").rglob(f"app_{language}.arb"))
    if len(found) != 1:
        sys.exit(f"app_{language}.arb: esperado 1 arquivo em lib/, achei {len(found)}")
    return found[0]


def entry(key: str, value: str, language: str) -> list[str]:
    lines = [f'  "{key}": {json.dumps(value, ensure_ascii=False)}']
    if language == "pt" and key in WITH_COUNT:
        meta = json.dumps({"placeholders": {"count": {"type": "int"}}}, indent=2)
        meta = meta.replace("\n", "\n  ")
        lines.append(f'  "@{key}": {meta}')
    return lines


def remove(text: str, key: str, path: pathlib.Path) -> str:
    """Apaga a linha da chave. Só serve para chave de uma linha, sem `@`."""
    pattern = re.compile(rf'^  "{key}": "(?:[^"\\]|\\.)*",\r?\n', re.MULTILINE)
    result, count = pattern.subn("", text)
    if count != 1 or f'"@{key}"' in text:
        sys.exit(f"{path}: não consegui apagar {key}; nada foi alterado")
    return result


def main() -> None:
    results = []
    # Confere os três antes de gravar qualquer um.
    for position, language in enumerate(LANGUAGES):
        path = find_arb(language)
        text = path.read_bytes().decode("utf-8")
        current = json.loads(text)
        newline = "\r\n" if "\r\n" in text else "\n"

        result = text
        removed = 0
        for key in UNUSED:
            if key in current:
                result = remove(result, key, path)
                removed += 1

        added: list[str] = []
        count = 0
        for key, values in TEXTS.items():
            if key in current:
                continue
            count += 1
            added.extend(entry(key, values[position], language))
        if added:
            head = result.rstrip()
            if not head.endswith("}"):
                sys.exit(f"{path}: não termina com '}}'")
            head = head[:-1].rstrip()
            result = head + (",\n" + ",\n".join(added) + "\n}\n").replace("\n", newline)
        json.loads(result)  # só grava se continuar sendo JSON válido
        results.append((path, text, result, count, removed))
    for path, text, result, count, removed in results:
        if result != text:
            path.write_bytes(result.encode("utf-8"))
        print(f"{path.name}: +{count} chaves, -{removed} chaves")


if __name__ == "__main__":
    main()
