"""E8-3: acrescenta as chaves de exportar e importar aos três arquivos ARB.

Rodar da raiz do projeto: python3 tools/e8_3_arb.py
Saída esperada: "+16 chaves" em cada arquivo na 1ª vez e "+0 chaves" na 2ª.
Não reformata o que já existe: só acrescenta no fim.
"""

import json
import pathlib
import sys

KEYS = [
    "boardExportFile",
    "boardFilesSectionTitle",
    "boardFilesHelp",
    "boardFilesExportAll",
    "boardFilesImport",
    "boardFileSaved",
    "boardFileNothingToExport",
    "boardFileExportFailed",
    "boardFileImporting",
    "boardFileImported",
    "boardFileInvalid",
    "boardFileNewer",
    "boardFileTooLarge",
    "boardFileImportFailed",
    "boardFileMissingMessage",
    "boardFileMissingContinue",
]

TEXTS = {
    "pt": [
        "Exportar arquivo",
        "Arquivo de pranchas",
        "Guarde uma cópia das pranchas no aparelho ou em um serviço de nuvem seu, ou traga pranchas de um arquivo. Importar só acrescenta: nada é substituído.",
        "Exportar todas as pranchas",
        "Importar pranchas",
        "{count, plural, =1{Arquivo salvo com 1 prancha.} other{Arquivo salvo com {count} pranchas.}}",
        "Ainda não há pranchas para exportar.",
        "Não foi possível salvar o arquivo. Tente novamente.",
        "Importando as pranchas…",
        "{count, plural, =1{1 prancha importada.} other{{count} pranchas importadas.}}",
        "Este arquivo não é um arquivo de pranchas do Privox ou está danificado.",
        "Este arquivo foi criado por uma versão mais nova do Privox. Atualize o app.",
        "O arquivo é grande demais.",
        "Não foi possível importar. Nada foi alterado.",
        "{count, plural, =1{Não foi possível baixar 1 pictograma. Verifique a internet. Se importar assim mesmo, o card fica sem a figura; gerar o PDF da prancha com internet baixa o que faltar.} other{Não foi possível baixar {count} pictogramas. Verifique a internet. Se importar assim mesmo, os cards ficam sem as figuras; gerar o PDF da prancha com internet baixa o que faltar.}}",
        "Importar assim mesmo",
    ],
    "es": [
        "Exportar archivo",
        "Archivo de tableros",
        "Guarda una copia de los tableros en el dispositivo o en un servicio en la nube tuyo, o trae tableros desde un archivo. Importar solo añade: no se sustituye nada.",
        "Exportar todos los tableros",
        "Importar tableros",
        "{count, plural, =1{Archivo guardado con 1 tablero.} other{Archivo guardado con {count} tableros.}}",
        "Todavía no hay tableros para exportar.",
        "No se pudo guardar el archivo. Vuelve a intentarlo.",
        "Importando los tableros…",
        "{count, plural, =1{1 tablero importado.} other{{count} tableros importados.}}",
        "Este archivo no es un archivo de tableros de Privox o está dañado.",
        "Este archivo se creó con una versión más reciente de Privox. Actualiza la aplicación.",
        "El archivo es demasiado grande.",
        "No se pudo importar. No se ha cambiado nada.",
        "{count, plural, =1{No se pudo descargar 1 pictograma. Revisa la conexión. Si importas de todos modos, la tarjeta quedará sin la imagen; generar el PDF del tablero con conexión descarga lo que falte.} other{No se pudieron descargar {count} pictogramas. Revisa la conexión. Si importas de todos modos, las tarjetas quedarán sin las imágenes; generar el PDF del tablero con conexión descarga lo que falte.}}",
        "Importar de todos modos",
    ],
    "en": [
        "Export file",
        "Board file",
        "Keep a copy of your boards on this device or in a cloud service of yours, or bring in boards from a file. Importing only adds: nothing is replaced.",
        "Export all boards",
        "Import boards",
        "{count, plural, =1{File saved with 1 board.} other{File saved with {count} boards.}}",
        "There are no boards to export yet.",
        "Couldn’t save the file. Please try again.",
        "Importing boards…",
        "{count, plural, =1{1 board imported.} other{{count} boards imported.}}",
        "This file isn’t a Privox board file, or it is damaged.",
        "This file was created by a newer version of Privox. Please update the app.",
        "The file is too large.",
        "Couldn’t import. Nothing was changed.",
        "{count, plural, =1{Couldn’t download 1 pictogram. Check your connection. If you import anyway, the card will have no picture; creating the board’s PDF while online downloads what is missing.} other{Couldn’t download {count} pictograms. Check your connection. If you import anyway, the cards will have no pictures; creating the board’s PDF while online downloads what is missing.}}",
        "Import anyway",
    ],
}

# Metadados só no arquivo-modelo (pt).
METADATA = {
    key: {"placeholders": {"count": {"type": "int"}}}
    for key in ("boardFileSaved", "boardFileImported", "boardFileMissingMessage")
}


def find_arb(language: str) -> pathlib.Path:
    found = sorted(pathlib.Path("lib").rglob(f"app_{language}.arb"))
    if len(found) != 1:
        sys.exit(f"app_{language}.arb: esperado 1 arquivo em lib/, achei {len(found)}")
    return found[0]


def entry(key: str, value: object) -> str:
    body = json.dumps(value, ensure_ascii=False, indent=2)
    body = body.replace("\n", "\n  ")
    return f'  "{key}": {body}'


def main() -> None:
    files = {language: find_arb(language) for language in TEXTS}
    for language, path in files.items():
        text = path.read_bytes().decode("utf-8")
        current = json.loads(text)
        newline = "\r\n" if "\r\n" in text else "\n"
        added = []
        count = 0
        for key, value in zip(KEYS, TEXTS[language], strict=True):
            if key in current:
                continue
            added.append(entry(key, value))
            count += 1
            if language == "pt" and key in METADATA:
                added.append(entry(f"@{key}", METADATA[key]))
        if added:
            head = text.rstrip()
            if not head.endswith("}"):
                sys.exit(f"{path}: não termina com '}}'")
            head = head[:-1].rstrip()
            block = (",\n" + ",\n".join(added) + "\n}\n").replace("\n", newline)
            result = head + block
            json.loads(result)  # só grava se continuar sendo JSON válido
            path.write_bytes(result.encode("utf-8"))
        print(f"{path.name}: +{count} chaves")


if __name__ == "__main__":
    main()
