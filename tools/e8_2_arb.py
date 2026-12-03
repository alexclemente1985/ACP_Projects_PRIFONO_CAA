"""E8-2: acrescenta as chaves de PDF e licenças aos três arquivos ARB.

Rodar da raiz do projeto: python3 tools/e8_2_arb.py
Saída esperada: "+9 chaves" em cada arquivo na 1ª vez e "+0 chaves" na 2ª.
Não reformata o que já existe: só acrescenta no fim.
"""

import json
import pathlib
import sys

KEYS = [
    "boardPrint",
    "boardSharePdf",
    "pdfPreparing",
    "pdfEmptyBoard",
    "pdfFailed",
    "pdfMissingTitle",
    "pdfMissingMessage",
    "pdfMissingContinue",
    "creditsLicenses",
]

TEXTS = {
    "pt": [
        "Imprimir",
        "Compartilhar PDF",
        "Preparando o PDF…",
        "Esta prancha ainda não tem cards. Adicione um card antes de gerar o PDF.",
        "Não foi possível gerar o PDF. Tente novamente.",
        "Faltam pictogramas",
        "{count, plural, =1{Não foi possível baixar 1 pictograma. Verifique a internet. Se continuar, esse card sairá sem a figura.} other{Não foi possível baixar {count} pictogramas. Verifique a internet. Se continuar, esses cards sairão sem as figuras.}}",
        "Continuar mesmo assim",
        "Licenças",
    ],
    "es": [
        "Imprimir",
        "Compartir PDF",
        "Preparando el PDF…",
        "Este tablero todavía no tiene tarjetas. Añade una tarjeta antes de generar el PDF.",
        "No se pudo generar el PDF. Vuelve a intentarlo.",
        "Faltan pictogramas",
        "{count, plural, =1{No se pudo descargar 1 pictograma. Revisa la conexión. Si continúas, esa tarjeta saldrá sin la imagen.} other{No se pudieron descargar {count} pictogramas. Revisa la conexión. Si continúas, esas tarjetas saldrán sin las imágenes.}}",
        "Continuar de todos modos",
        "Licencias",
    ],
    "en": [
        "Print",
        "Share PDF",
        "Preparing the PDF…",
        "This board has no cards yet. Add a card before creating the PDF.",
        "Couldn’t create the PDF. Please try again.",
        "Missing pictograms",
        "{count, plural, =1{Couldn’t download 1 pictogram. Check your connection. If you continue, that card will have no picture.} other{Couldn’t download {count} pictograms. Check your connection. If you continue, those cards will have no pictures.}}",
        "Continue anyway",
        "Licenses",
    ],
}

# Metadados só no arquivo-modelo (pt).
METADATA = {"pdfMissingMessage": {"placeholders": {"count": {"type": "int"}}}}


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
