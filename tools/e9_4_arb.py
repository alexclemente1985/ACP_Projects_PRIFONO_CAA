"""E9-4: frase das fotos no PDF, aviso de imagem faltando e direitos das fotos.

Rodar da raiz do projeto: python3 tools/e9_4_arb.py
Saída esperada em cada arquivo: "+3 chaves, ~1 texto(s)" na 1ª vez e
"+0 chaves, ~0 texto(s)" na 2ª. Acrescenta as chaves novas no fim e troca só o
VALOR de `photoNoticeBody`. No português também entra o
`@pdfMissingImagesMessage`, que declara o parâmetro `count`.
"""

import json
import pathlib
import re
import sys

NEW_KEYS = [
    "pdfPhotosNotice",
    "pdfMissingImagesTitle",
    "pdfMissingImagesMessage",
]

NEW_TEXTS = {
    "pt": [
        "As fotografias incorporadas pelo usuário são conteúdos independentes e não fazem parte dos recursos do ARASAAC.",
        "Faltam imagens",
        "{count, plural, =1{1 card sairá sem a imagem: a foto não está no aparelho ou o pictograma não pôde ser baixado.} other{{count} cards sairão sem a imagem: há fotos que não estão no aparelho ou pictogramas que não puderam ser baixados.}}",
    ],
    "es": [
        # Frase exata sugerida pelo ARASAAC em 09/12/2026.
        "Las fotografías incorporadas por el usuario son contenidos independientes y no forman parte de los recursos de ARASAAC.",
        "Faltan imágenes",
        "{count, plural, =1{1 tarjeta saldrá sin la imagen: la foto no está en el dispositivo o no se pudo descargar el pictograma.} other{{count} tarjetas saldrán sin la imagen: hay fotos que no están en el dispositivo o pictogramas que no se pudieron descargar.}}",
    ],
    "en": [
        "Photographs added by the user are independent content and are not part of the ARASAAC resources.",
        "Missing images",
        "{count, plural, =1{1 card will have no picture: the photo is not on this device or the pictogram could not be downloaded.} other{{count} cards will have no picture: some photos are not on this device or some pictograms could not be downloaded.}}",
    ],
}

CHANGED_KEY = "photoNoticeBody"

CHANGED_TEXTS = {
    "pt": "As fotos dos cards são guardadas só aqui, e a ACP Projects não as recebe. Se o aparelho for perdido ou quebrar, elas se perdem junto. Para não perdê-las, exporte as pranchas e guarde o arquivo fora do aparelho.\n\nUse apenas fotos que você tem direito de usar. Se aparecerem pessoas reconhecíveis, tenha a permissão delas, ou do responsável, antes de usar ou compartilhar a foto.",
    "es": "Las fotos de las tarjetas se guardan solo aquí, y ACP Projects no las recibe. Si el dispositivo se pierde o se estropea, se pierden con él. Para no perderlas, exporta los tableros y guarda el archivo fuera del dispositivo.\n\nUsa solo fotos que tengas derecho a usar. Si aparecen personas identificables, pide su permiso, o el de su responsable, antes de usar o compartir la foto.",
    "en": "Card photos are kept only here, and ACP Projects does not receive them. If the device is lost or breaks, they are lost with it. To keep them safe, export the boards and store the file outside the device.\n\nOnly use photos you have the right to use. If people can be recognized, get their permission, or their guardian's, before using or sharing the photo.",
}

# Só o modelo (português) declara os parâmetros.
META = {
    "pdfMissingImagesMessage": {
        "placeholders": {"count": {"type": "int"}},
    },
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


def swap_value(path: pathlib.Path, text: str, value: str) -> tuple[str, int]:
    """Troca o valor de CHANGED_KEY sem reformatar o resto."""
    if CHANGED_KEY not in json.loads(text):
        sys.exit(f"{path.name}: falta a chave {CHANGED_KEY}; rode antes tools/e9_2_arb.py")
    pattern = re.compile(r'^(\s*"%s":\s*)(".*?")(,?)[ \t]*(\r?)$' % CHANGED_KEY, re.M)
    new_value = json.dumps(value, ensure_ascii=False)
    changed = 0

    def swap(match: re.Match[str]) -> str:
        nonlocal changed
        if match.group(2) == new_value:
            return match.group(0)
        changed += 1
        return match.group(1) + new_value + match.group(3) + match.group(4)

    result = pattern.sub(swap, text)
    if json.loads(result)[CHANGED_KEY] != value:
        sys.exit(f"{path}: a troca não ficou como esperado; nada foi gravado")
    return result, changed


def main() -> None:
    for language, texts in NEW_TEXTS.items():
        if len(texts) != len(NEW_KEYS):
            sys.exit(f"{language}: {len(texts)} textos para {len(NEW_KEYS)} chaves")
        path = find_arb(language)
        original = path.read_bytes().decode("utf-8")
        text, changed = swap_value(path, original, CHANGED_TEXTS[language])
        current = json.loads(text)
        newline = "\r\n" if "\r\n" in text else "\n"
        added: list[str] = []
        count = 0
        for key, value in zip(NEW_KEYS, texts, strict=True):
            if key in current:
                continue
            count += 1
            added.extend(entry(key, value, language))
        if added:
            head = text.rstrip()
            if not head.endswith("}"):
                sys.exit(f"{path}: não termina com '}}'")
            head = head[:-1].rstrip()
            block = (",\n" + ",\n".join(added) + "\n}\n").replace("\n", newline)
            text = head + block
        if text != original:
            json.loads(text)  # só grava se continuar sendo JSON válido
            path.write_bytes(text.encode("utf-8"))
        print(f"{path.name}: +{count} chaves, ~{changed} texto(s)")


if __name__ == "__main__":
    main()
