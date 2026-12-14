"""E13-1: textos do aviso de atualização (ADR-073).

Rodar da raiz do projeto: python3 tools/e13_1_arb.py
Saída esperada em cada arquivo: "+8 chaves" na 1ª vez e "+0 chaves" na 2ª.
Só acrescenta chaves no fim. "Fechar" reaproveita a chave `commonClose`.
"""

import json
import pathlib
import sys

# chave -> (pt, es, en)
TEXTS = {
    "updateAvailable": (
        "Há uma versão nova do Privox.",
        "Hay una versión nueva de Privox.",
        "A new version of Privox is available.",
    ),
    "updateNow": ("Atualizar", "Actualizar", "Update"),
    "updateNotNow": ("Agora não", "Ahora no", "Not now"),
    "updateDownloading": (
        "Baixando a atualização. Você pode continuar usando o app.",
        "Descargando la actualización. Puedes seguir usando la app.",
        "Downloading the update. You can keep using the app.",
    ),
    "updateReady": (
        "Atualização baixada. Reinicie o Privox para concluir.",
        "Actualización descargada. Reinicia Privox para terminar.",
        "Update downloaded. Restart Privox to finish.",
    ),
    "updateRestart": ("Reiniciar", "Reiniciar", "Restart"),
    "updateLater": ("Depois", "Más tarde", "Later"),
    "updateFailed": (
        "Não foi possível atualizar agora. Você também pode atualizar pela Play Store.",
        "No se pudo actualizar ahora. También puedes actualizar desde Play Store.",
        "Could not update now. You can also update from the Play Store.",
    ),
}

LANGUAGES = ("pt", "es", "en")


def find_arb(language: str) -> pathlib.Path:
    found = sorted(pathlib.Path("lib").rglob(f"app_{language}.arb"))
    if len(found) != 1:
        sys.exit(f"app_{language}.arb: esperado 1 arquivo em lib/, achei {len(found)}")
    return found[0]


def main() -> None:
    results = []
    # Confere os três antes de gravar qualquer um.
    for position, language in enumerate(LANGUAGES):
        path = find_arb(language)
        text = path.read_bytes().decode("utf-8")
        current = json.loads(text)
        newline = "\r\n" if "\r\n" in text else "\n"
        added = [
            f'  "{key}": {json.dumps(values[position], ensure_ascii=False)}'
            for key, values in TEXTS.items()
            if key not in current
        ]
        result = text
        if added:
            head = text.rstrip()
            if not head.endswith("}"):
                sys.exit(f"{path}: não termina com '}}'")
            head = head[:-1].rstrip()
            block = (",\n" + ",\n".join(added) + "\n}\n").replace("\n", newline)
            result = head + block
            json.loads(result)  # só grava se continuar sendo JSON válido
        results.append((path, text, result, len(added)))
    for path, text, result, count in results:
        if result != text:
            path.write_bytes(result.encode("utf-8"))
        print(f"{path.name}: +{count} chaves")


if __name__ == "__main__":
    main()
