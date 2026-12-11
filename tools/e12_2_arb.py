"""E12-2: textos dos perfis (ADR-069).

Rodar da raiz do projeto: python3 tools/e12_2_arb.py
Saída esperada em cada arquivo: "+17 chaves" na 1ª vez e "+0 chaves" na 2ª.
Só acrescenta chaves no fim; não troca texto já aplicado. No português entram
também os `@chave` que declaram os parâmetros.
"""

import json
import pathlib
import sys

KEYS = [
    "boardsTitleWithProfile",
    "profileDefaultName",
    "profilesTitle",
    "profilesButtonHint",
    "profileInUse",
    "profileInUseAnnounce",
    "profileNew",
    "profileRename",
    "profileDelete",
    "profileNameLabel",
    "profileNameHelp",
    "profileNameRequired",
    "profileDeleteTitle",
    "profileDeleteMessage",
    "profileDeleteLast",
    "boardFilesExportAllProfile",
    "commonClose",
]

TEXTS = {
    "pt": [
        "Pranchas · {name}",
        "Perfil 1",
        "Perfis",
        "Trocar, criar, renomear ou excluir perfis",
        "Em uso",
        "Em uso: {name}.",
        "Novo perfil",
        "Renomear perfil",
        "Excluir perfil",
        "Nome ou código do perfil",
        "Use só um nome ou código, como “Casa” ou “A1”. Não use dados pessoais, como o nome completo de uma pessoa.",
        "Dê um nome ao perfil.",
        "Excluir perfil?",
        "O perfil “{name}” será excluído. {count, plural, =0{Ele não tem pranchas.} =1{A prancha dele e os cards dela também serão excluídos.} other{As {count} pranchas dele e os cards delas também serão excluídos.}} Isso não pode ser desfeito.",
        "O último perfil não pode ser excluído.",
        "Exportar todas as pranchas de “{name}”",
        "Fechar",
    ],
    "es": [
        "Tableros · {name}",
        "Perfil 1",
        "Perfiles",
        "Cambiar, crear, renombrar o eliminar perfiles",
        "En uso",
        "En uso: {name}.",
        "Nuevo perfil",
        "Renombrar perfil",
        "Eliminar perfil",
        "Nombre o código del perfil",
        "Usa solo un nombre o código, como “Casa” o “A1”. No uses datos personales, como el nombre completo de una persona.",
        "Ponle un nombre al perfil.",
        "¿Eliminar perfil?",
        "El perfil “{name}” se eliminará. {count, plural, =0{No tiene tableros.} =1{Su tablero y las tarjetas de este también se eliminarán.} other{Sus {count} tableros y las tarjetas de estos también se eliminarán.}} Esta acción no se puede deshacer.",
        "El último perfil no se puede eliminar.",
        "Exportar todos los tableros de “{name}”",
        "Cerrar",
    ],
    "en": [
        "Boards · {name}",
        "Profile 1",
        "Profiles",
        "Switch, create, rename or delete profiles",
        "In use",
        "In use: {name}.",
        "New profile",
        "Rename profile",
        "Delete profile",
        "Profile name or code",
        "Use only a name or code, like “Home” or “A1”. Do not use personal data, such as a person’s full name.",
        "Give the profile a name.",
        "Delete profile?",
        "The profile “{name}” will be deleted. {count, plural, =0{It has no boards.} =1{Its board and the cards on it will be deleted too.} other{Its {count} boards and the cards on them will be deleted too.}} This cannot be undone.",
        "The last profile cannot be deleted.",
        "Export all boards in “{name}”",
        "Close",
    ],
}

# Só o modelo (português) declara os parâmetros.
META = {
    "boardsTitleWithProfile": {"placeholders": {"name": {"type": "String"}}},
    "profileInUseAnnounce": {"placeholders": {"name": {"type": "String"}}},
    "profileDeleteMessage": {
        "placeholders": {"name": {"type": "String"}, "count": {"type": "int"}},
    },
    "boardFilesExportAllProfile": {"placeholders": {"name": {"type": "String"}}},
}


def find_arb(language: str) -> pathlib.Path:
    found = sorted(pathlib.Path("lib").rglob(f"app_{language}.arb"))
    if len(found) != 1:
        sys.exit(f"app_{language}.arb: esperado 1 arquivo em lib/, achei {len(found)}")
    return found[0]


def entry(key: str, value: str, language: str) -> list[str]:
    lines = [f'  "{key}": {json.dumps(value, ensure_ascii=False)}']
    if language == "pt" and key in META:
        meta = json.dumps(META[key], ensure_ascii=False, indent=2)
        meta = meta.replace("\n", "\n  ")
        lines.append(f'  "@{key}": {meta}')
    return lines


def main() -> None:
    results = []
    # Confere os três antes de gravar qualquer um.
    for language, texts in TEXTS.items():
        if len(texts) != len(KEYS):
            sys.exit(f"{language}: {len(texts)} textos para {len(KEYS)} chaves")
        path = find_arb(language)
        text = path.read_bytes().decode("utf-8")
        current = json.loads(text)
        newline = "\r\n" if "\r\n" in text else "\n"
        added: list[str] = []
        count = 0
        for key, value in zip(KEYS, texts, strict=True):
            if key in current:
                continue
            count += 1
            added.extend(entry(key, value, language))
        result = text
        if added:
            head = text.rstrip()
            if not head.endswith("}"):
                sys.exit(f"{path}: não termina com '}}'")
            head = head[:-1].rstrip()
            block = (",\n" + ",\n".join(added) + "\n}\n").replace("\n", newline)
            result = head + block
            json.loads(result)  # só grava se continuar sendo JSON válido
        results.append((path, text, result, count))
    for path, text, result, count in results:
        if result != text:
            path.write_bytes(result.encode("utf-8"))
        print(f"{path.name}: +{count} chaves")


if __name__ == "__main__":
    main()
