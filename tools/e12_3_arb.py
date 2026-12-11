"""E12-3: textos do tutorial em carrossel (ADR-069).

Rodar da raiz do projeto: python3 tools/e12_3_arb.py
Saída esperada em cada arquivo: "+19 chaves" na 1ª vez e "+0 chaves" na 2ª.
Só acrescenta chaves no fim. No português entram também os `@chave` que
declaram os parâmetros.
"""

import json
import pathlib
import sys

# chave -> (pt, es, en)
TEXTS = {
    "tutorialSkip": ("Pular", "Omitir", "Skip"),
    "tutorialNext": ("Próximo", "Siguiente", "Next"),
    "tutorialPrevious": ("Anterior", "Anterior", "Back"),
    "tutorialDone": ("Concluir", "Terminar", "Done"),
    "tutorialStepOf": (
        "Passo {current} de {total}",
        "Paso {current} de {total}",
        "Step {current} of {total}",
    ),
    "tutorialHelpTooltip": (
        "Ajuda: como usar o Privox",
        "Ayuda: cómo usar Privox",
        "Help: how to use Privox",
    ),
    "tutorialSettingsButton": ("Ver o tutorial", "Ver el tutorial", "View the tutorial"),
    "tutorialStep1Title": ("Toque para falar", "Toca para hablar", "Tap to speak"),
    "tutorialStep1Body": (
        "Toque num card e o Privox fala a palavra dele. O card também entra na barra de frase, no alto da tela. Alguns cards abrem outra prancha depois de falar.",
        "Toca una tarjeta y Privox dice su palabra. La tarjeta también entra en la barra de frase, en la parte de arriba. Algunas tarjetas abren otro tablero después de hablar.",
        "Tap a card and Privox says its word. The card is also added to the sentence bar at the top. Some cards open another board after speaking.",
    ),
    "tutorialStep2Title": ("A barra de frase", "La barra de frase", "The sentence bar"),
    "tutorialStep2Body": (
        "Os cards que você toca formam uma frase na barra. Toque no botão de falar para ouvir a frase inteira. Dá para apagar a última palavra, limpar tudo e arrastar as palavras para mudar a ordem.",
        "Las tarjetas que tocas forman una frase en la barra. Toca el botón de hablar para oír la frase completa. Puedes borrar la última palabra, borrar todo y arrastrar las palabras para cambiar el orden.",
        "The cards you tap build a sentence in the bar. Tap the speak button to hear the whole sentence. You can delete the last word, clear everything and drag words to change their order.",
    ),
    "tutorialStep3Title": ("Cadeado e PIN", "Candado y PIN", "Lock and PIN"),
    "tutorialStep3Body": (
        "Criar e editar só é possível no modo de edição. Segure o cadeado por 1,5 segundo para entrar. Se você ligou um PIN nos Ajustes, toque no cadeado e digite o PIN. A edição trava sozinha depois de um tempo sem toques e quando o app vai para segundo plano.",
        "Crear y editar solo es posible en el modo de edición. Mantén pulsado el candado 1,5 segundos para entrar. Si activaste un PIN en Ajustes, toca el candado y escribe el PIN. La edición se bloquea sola tras un tiempo sin toques y cuando la app pasa a segundo plano.",
        "Creating and editing only works in edit mode. Hold the lock for 1.5 seconds to enter. If you turned on a PIN in Settings, tap the lock and enter the PIN. Editing locks by itself after a while without touches and when the app goes to the background.",
    ),
    "tutorialStep4Title": (
        "Criar, editar e arrastar",
        "Crear, editar y arrastrar",
        "Create, edit and drag",
    ),
    "tutorialStep4Body": (
        "No modo de edição, toque num + para criar um card: texto, pictograma do ARASAAC ou foto sua, cor e tamanho. Toque num card para editar. Segure e arraste para mover; soltar sobre outro card troca os dois de lugar. Com leitor de tela, use o botão Mover… do editor.",
        "En el modo de edición, toca un + para crear una tarjeta: texto, pictograma de ARASAAC o foto tuya, color y tamaño. Toca una tarjeta para editarla. Mantén pulsado y arrastra para moverla; soltarla sobre otra tarjeta intercambia las dos. Con lector de pantalla, usa el botón Mover… del editor.",
        "In edit mode, tap a + to create a card: text, an ARASAAC pictogram or your own photo, color and size. Tap a card to edit it. Press and drag to move it; dropping it on another card swaps the two. With a screen reader, use the Move… button in the editor.",
    ),
    "tutorialStep5Title": ("Imprimir e guardar", "Imprimir y guardar", "Print and save"),
    "tutorialStep5Body": (
        "No modo de edição, o menu ⋮ de cada prancha tem Imprimir, Compartilhar PDF e Exportar arquivo. O botão de arquivo, no alto da lista, exporta todas as pranchas do perfil ou importa pranchas de um arquivo. Importar só acrescenta. Guarde o arquivo fora do aparelho para ter uma cópia.",
        "En el modo de edición, el menú ⋮ de cada tablero tiene Imprimir, Compartir PDF y Exportar archivo. El botón de archivo, arriba de la lista, exporta todos los tableros del perfil o importa tableros desde un archivo. Importar solo añade. Guarda el archivo fuera del dispositivo para tener una copia.",
        "In edit mode, the ⋮ menu of each board has Print, Share PDF and Export file. The file button at the top of the list exports all boards of the profile or imports boards from a file. Importing only adds. Keep the file outside the device to have a copy.",
    ),
    "tutorialStep6Title": (
        "Perfis, Ajustes e ajuda",
        "Perfiles, Ajustes y ayuda",
        "Profiles, Settings and help",
    ),
    "tutorialStep6Body": (
        "Perfis separam conjuntos de pranchas no mesmo aparelho, por exemplo um para cada criança. No modo de edição, toque no título da lista de pranchas para trocar ou criar perfis; use só um nome ou código, nunca dados pessoais. Nos Ajustes ficam o tema, o PIN, o bloqueio automático e o idioma. O botão ? abre este tutorial quando você quiser.",
        "Los perfiles separan conjuntos de tableros en el mismo dispositivo, por ejemplo uno para cada niño. En el modo de edición, toca el título de la lista de tableros para cambiar o crear perfiles; usa solo un nombre o código, nunca datos personales. En Ajustes están el tema, el PIN, el bloqueo automático y el idioma. El botón ? abre este tutorial cuando quieras.",
        "Profiles keep sets of boards separate on the same device, for example one for each child. In edit mode, tap the title of the board list to switch or create profiles; use only a name or code, never personal data. Settings has the theme, PIN, automatic lock and language. The ? button opens this tutorial whenever you want.",
    ),
}

LANGUAGES = ("pt", "es", "en")

# Só o modelo (português) declara os parâmetros.
META = {
    "tutorialStepOf": {
        "placeholders": {"current": {"type": "int"}, "total": {"type": "int"}},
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
    results = []
    # Confere os três antes de gravar qualquer um.
    for position, language in enumerate(LANGUAGES):
        path = find_arb(language)
        text = path.read_bytes().decode("utf-8")
        current = json.loads(text)
        newline = "\r\n" if "\r\n" in text else "\n"
        added: list[str] = []
        count = 0
        for key, values in TEXTS.items():
            if key in current:
                continue
            count += 1
            added.extend(entry(key, values[position], language))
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
