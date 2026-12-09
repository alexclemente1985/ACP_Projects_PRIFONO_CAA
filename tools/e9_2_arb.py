"""E9-2: textos da foto do card (câmera e galeria) nos três arquivos ARB.

Rodar da raiz do projeto: python3 tools/e9_2_arb.py
Saída esperada: "+18 chaves" em cada arquivo na 1ª vez e "+0 chaves" na 2ª.
Não reformata o que já existe: só acrescenta no fim. No português também
entra o `@photoSizeNoticeBody`, que declara o parâmetro `megabytes`.
"""

import json
import pathlib
import sys

KEYS = [
    "cardImageSectionTitle",
    "cardPhotoChoose",
    "cardPhotoChange",
    "cardPhotoRemove",
    "cardPhotoSourceTitle",
    "cardPhotoTake",
    "cardPhotoGallery",
    "cardPhotoProcessing",
    "cardPhotoReady",
    "photoErrorTooLarge",
    "photoErrorUnreadable",
    "photoErrorPickerFailed",
    "photoErrorSaveFailed",
    "photoNoticeTitle",
    "photoNoticeBody",
    "photoNoticeOk",
    "photoSizeNoticeTitle",
    "photoSizeNoticeBody",
]

TEXTS = {
    "pt": [
        "Imagem",
        "Foto",
        "Trocar foto",
        "Remover foto",
        "Foto do card",
        "Tirar foto",
        "Escolher da galeria",
        "Preparando a foto…",
        "Foto adicionada ao card.",
        "Esta imagem é grande demais. Escolha outra.",
        "Não foi possível ler esta imagem. Escolha outra.",
        "Não foi possível abrir a câmera ou a galeria. Tente de novo.",
        "Não foi possível guardar a foto no aparelho. Confira se há espaço livre.",
        "As fotos ficam neste aparelho",
        "As fotos dos cards são guardadas só aqui, e a ACP Projects não as recebe. Se o aparelho for perdido ou quebrar, elas se perdem junto. Para não perdê-las, exporte as pranchas e guarde o arquivo fora do aparelho.",
        "Entendi",
        "Muitas fotos guardadas",
        "As fotos já ocupam {megabytes} MB. Perto de 25 MB, a cópia de segurança automática do Android deixa de ser feita. Exporte as pranchas e guarde o arquivo fora do aparelho.",
    ],
    "es": [
        "Imagen",
        "Foto",
        "Cambiar foto",
        "Quitar foto",
        "Foto de la tarjeta",
        "Hacer foto",
        "Elegir de la galería",
        "Preparando la foto…",
        "Foto añadida a la tarjeta.",
        "Esta imagen es demasiado grande. Elige otra.",
        "No se pudo leer esta imagen. Elige otra.",
        "No se pudo abrir la cámara o la galería. Vuelve a intentarlo.",
        "No se pudo guardar la foto en el dispositivo. Comprueba que haya espacio libre.",
        "Las fotos se quedan en este dispositivo",
        "Las fotos de las tarjetas se guardan solo aquí, y ACP Projects no las recibe. Si el dispositivo se pierde o se estropea, se pierden con él. Para no perderlas, exporta los tableros y guarda el archivo fuera del dispositivo.",
        "Entendido",
        "Muchas fotos guardadas",
        "Las fotos ya ocupan {megabytes} MB. Cerca de 25 MB, la copia de seguridad automática de Android deja de hacerse. Exporta los tableros y guarda el archivo fuera del dispositivo.",
    ],
    "en": [
        "Image",
        "Photo",
        "Change photo",
        "Remove photo",
        "Card photo",
        "Take a photo",
        "Choose from gallery",
        "Preparing the photo…",
        "Photo added to the card.",
        "This image is too large. Choose another one.",
        "This image could not be read. Choose another one.",
        "The camera or the gallery could not be opened. Try again.",
        "The photo could not be saved on the device. Check that there is free space.",
        "Photos stay on this device",
        "Card photos are kept only here, and ACP Projects does not receive them. If the device is lost or breaks, they are lost with it. To keep them safe, export the boards and store the file outside the device.",
        "Got it",
        "Many photos stored",
        "Photos already take up {megabytes} MB. Near 25 MB, Android's automatic backup stops working. Export the boards and store the file outside the device.",
    ],
}

# Só o modelo (português) declara os parâmetros.
META = {
    "photoSizeNoticeBody": {
        "placeholders": {"megabytes": {"type": "int"}},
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


def main() -> None:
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
