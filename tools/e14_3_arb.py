"""E14-3: textos do tutorial redesenhado (ADR-076).

Rodar da raiz do projeto: python3 tools/e14_3_arb.py
Saída esperada na 1ª vez: "+43 chaves, -7 chaves" e textos trocados
(6 no pt, 6 no es, 5 no en); na 2ª, tudo zero.
Apaga os textos corridos antigos, acrescenta os novos no fim e troca o valor
de alguns que continuam.
"""

import json
import pathlib
import re
import sys

# chaves novas -> (pt, es, en)
NEW = {
    "tutorialStart": ("Começar a usar", "Empezar a usar", "Start using"),
    "tutorialStep1Subtitle": (
        "Um toque é suficiente para se comunicar.",
        "Un toque basta para comunicarse.",
        "One tap is enough to communicate.",
    ),
    "tutorialStep1Item1Title": (
        "Toque em um card",
        "Toca una tarjeta",
        "Tap a card",
    ),
    "tutorialStep1Item1Body": (
        "O Privox fala a palavra e adiciona o card à barra de frase, no alto da tela.",
        "Privox dice la palabra y añade la tarjeta a la barra de frase, arriba.",
        "Privox says the word and adds the card to the sentence bar at the top.",
    ),
    "tutorialStep1Item2Title": (
        "Explore outras pranchas",
        "Explora otros tableros",
        "Explore other boards",
    ),
    "tutorialStep1Item2Body": (
        "Alguns cards abrem outra prancha depois que a palavra é falada.",
        "Algunas tarjetas abren otro tablero después de decir la palabra.",
        "Some cards open another board after the word is spoken.",
    ),
    "tutorialStep2Subtitle": (
        "Os cards tocados aparecem na barra de frase.",
        "Las tarjetas que tocas aparecen en la barra de frase.",
        "The cards you tap appear in the sentence bar.",
    ),
    "tutorialStep2Item1Title": (
        "Ouça a frase inteira",
        "Escucha la frase completa",
        "Hear the whole sentence",
    ),
    "tutorialStep2Item1Body": (
        "Toque no botão de falar para ouvir todos os cards da barra.",
        "Toca el botón de hablar para oír todas las tarjetas de la barra.",
        "Tap the speak button to hear every card in the bar.",
    ),
    "tutorialStep2Item2Title": (
        "Apague com controle",
        "Borra con control",
        "Delete with control",
    ),
    "tutorialStep2Item2Body": (
        "Apague só a última palavra ou limpe toda a frase.",
        "Borra solo la última palabra o toda la frase.",
        "Delete just the last word or clear the whole sentence.",
    ),
    "tutorialStep2Item3Title": (
        "Mude a ordem",
        "Cambia el orden",
        "Change the order",
    ),
    "tutorialStep2Item3Body": (
        "Arraste os cards na barra para reorganizar a frase.",
        "Arrastra las tarjetas en la barra para reorganizar la frase.",
        "Drag the cards in the bar to rearrange the sentence.",
    ),
    "tutorialStep3Subtitle": (
        "Só quem desbloqueia pode criar ou editar.",
        "Solo quien desbloquea puede crear o editar.",
        "Only whoever unlocks can create or edit.",
    ),
    "tutorialStep3Item1Title": ("Sem PIN", "Sin PIN", "Without a PIN"),
    "tutorialStep3Item1Body": (
        "Segure o cadeado por 1,5 segundo para entrar no modo de edição.",
        "Mantén pulsado el candado 1,5 segundos para entrar en el modo de edición.",
        "Hold the lock for 1.5 seconds to enter edit mode.",
    ),
    "tutorialStep3Item2Title": ("Com PIN", "Con PIN", "With a PIN"),
    "tutorialStep3Item2Body": (
        "Toque no cadeado e digite o código definido nos Ajustes.",
        "Toca el candado y escribe el código definido en Ajustes.",
        "Tap the lock and enter the code set in Settings.",
    ),
    "tutorialStep3Item3Title": (
        "Bloqueio automático",
        "Bloqueo automático",
        "Automatic lock",
    ),
    "tutorialStep3Item3Body": (
        "A edição trava após um tempo sem toques ou quando o app vai para segundo plano.",
        "La edición se bloquea tras un tiempo sin toques o cuando la app pasa a segundo plano.",
        "Editing locks after a while without touches or when the app goes to the background.",
    ),
    "tutorialStep4Subtitle": (
        "No modo de edição, deixe seus cards e pranchas do seu jeito.",
        "En el modo de edición, deja tus tarjetas y tableros a tu manera.",
        "In edit mode, make your cards and boards your own.",
    ),
    "tutorialStep4Item1Title": ("Crie um card", "Crea una tarjeta", "Create a card"),
    "tutorialStep4Item1Body": (
        "Toque em + e use texto, pictograma do ARASAAC ou foto. Escolha também a cor e o tamanho.",
        "Toca + y usa texto, pictograma de ARASAAC o foto. Elige también el color y el tamaño.",
        "Tap + and use text, an ARASAAC pictogram or a photo. Choose the color and size too.",
    ),
    "tutorialStep4Item2Title": ("Edite e mova", "Edita y mueve", "Edit and move"),
    "tutorialStep4Item2Body": (
        "Toque no card para editar. Segure e arraste para mover; solte sobre outro card para trocar os dois de lugar.",
        "Toca la tarjeta para editarla. Mantén pulsado y arrastra para moverla; suéltala sobre otra para intercambiarlas.",
        "Tap the card to edit it. Press and drag to move it; drop it on another card to swap the two.",
    ),
    "tutorialStep4Item3Title": (
        "Com leitor de tela",
        "Con lector de pantalla",
        "With a screen reader",
    ),
    "tutorialStep4Item3Body": (
        "Use o botão “Mover…” no editor para mudar o card de posição.",
        "Usa el botón “Mover…” del editor para cambiar la tarjeta de posición.",
        "Use the “Move…” button in the editor to change the card's position.",
    ),
    "tutorialStep5Subtitle": (
        "Compartilhe suas pranchas e mantenha uma cópia de segurança.",
        "Comparte tus tableros y conserva una copia de seguridad.",
        "Share your boards and keep a safety copy.",
    ),
    "tutorialStep5Item1Title": (
        "No menu de cada prancha",
        "En el menú de cada tablero",
        "In each board's menu",
    ),
    "tutorialStep5Item1Body": (
        "Imprima, compartilhe em PDF ou exporte o arquivo da prancha.",
        "Imprime, comparte en PDF o exporta el archivo del tablero.",
        "Print, share as PDF or export the board file.",
    ),
    "tutorialStep5Item2Title": (
        "Na lista de pranchas",
        "En la lista de tableros",
        "In the board list",
    ),
    "tutorialStep5Item2Body": (
        "Exporte todas as pranchas do perfil ou importe um arquivo. A importação só acrescenta conteúdo.",
        "Exporta todos los tableros del perfil o importa un archivo. Importar solo añade contenido.",
        "Export all boards of the profile or import a file. Importing only adds content.",
    ),
    "tutorialStep5Item3Title": (
        "Faça uma cópia de segurança",
        "Haz una copia de seguridad",
        "Make a safety copy",
    ),
    "tutorialStep5Item3Body": (
        "Salve o “Backup de todos os perfis” e guarde o arquivo fora do aparelho.",
        "Guarda la “Copia de todos los perfiles” y conserva el archivo fuera del dispositivo.",
        "Save the “Backup of all profiles” and keep the file outside the device.",
    ),
    "tutorialStep6Subtitle": (
        "Perfis, preferências e ajuda em um só lugar.",
        "Perfiles, preferencias y ayuda en un solo lugar.",
        "Profiles, preferences and help in one place.",
    ),
    "tutorialStep6Item1Title": (
        "Um perfil para cada pessoa",
        "Un perfil para cada persona",
        "One profile for each person",
    ),
    "tutorialStep6Item1Body": (
        "No modo de edição, toque no título da lista para trocar ou criar perfis. Use apenas um nome ou código, sem dados pessoais.",
        "En el modo de edición, toca el título de la lista para cambiar o crear perfiles. Usa solo un nombre o código, sin datos personales.",
        "In edit mode, tap the list title to switch or create profiles. Use only a name or code, no personal data.",
    ),
    "tutorialStep6Item2Title": (
        "Suas preferências",
        "Tus preferencias",
        "Your preferences",
    ),
    "tutorialStep6Item2Body": (
        "Nos Ajustes, configure tema, PIN, bloqueio automático e idioma.",
        "En Ajustes, configura tema, PIN, bloqueo automático e idioma.",
        "In Settings, set up theme, PIN, automatic lock and language.",
    ),
    "tutorialStep6Item3Title": (
        "Ajuda sempre disponível",
        "Ayuda siempre disponible",
        "Help always at hand",
    ),
    "tutorialStep6Item3Body": (
        "Toque em ? para abrir este tutorial quando quiser.",
        "Toca ? para abrir este tutorial cuando quieras.",
        "Tap ? to open this tutorial whenever you want.",
    ),
    "tutorialStep6Item4Title": ("Atualizações", "Actualizaciones", "Updates"),
    "tutorialStep6Item4Body": (
        "Um ícone no alto da tela avisa que há versão nova. A atualização é feita no modo de edição.",
        "Un icono en la parte de arriba avisa de una versión nueva. Se actualiza en el modo de edición.",
        "An icon at the top of the screen tells you about a new version. Update it in edit mode.",
    ),
}

# chaves que continuam, com valor novo -> (pt, es, en)
CHANGED = {
    "tutorialPrevious": ("Voltar", "Atrás", "Back"),
    "tutorialStep2Title": ("Monte sua frase", "Forma tu frase", "Build your sentence"),
    "tutorialStep3Title": (
        "Proteja o modo de edição",
        "Protege el modo de edición",
        "Protect edit mode",
    ),
    "tutorialStep4Title": ("Crie e organize", "Crea y organiza", "Create and organize"),
    "tutorialStep5Title": ("Imprima e guarde", "Imprime y guarda", "Print and keep"),
    "tutorialStep6Title": (
        "Ajuste o Privox para você",
        "Ajusta Privox a tu gusto",
        "Make Privox yours",
    ),
}

# Os textos corridos e o "Concluir", que ninguém mais usa.
UNUSED = tuple(f"tutorialStep{n}Body" for n in range(1, 7)) + ("tutorialDone",)

LANGUAGES = ("pt", "es", "en")


def find_arb(language: str) -> pathlib.Path:
    found = sorted(pathlib.Path("lib").rglob(f"app_{language}.arb"))
    if len(found) != 1:
        sys.exit(f"app_{language}.arb: esperado 1 arquivo em lib/, achei {len(found)}")
    return found[0]


def line_of(key: str) -> re.Pattern:
    return re.compile(
        rf'^(  "{key}": )"(?:[^"\\]|\\.)*"(,?)(\r?\n)', re.MULTILINE
    )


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
            if key not in current:
                continue
            match = line_of(key).search(result)
            if match is None or not match.group(2) or f'"@{key}"' in result:
                sys.exit(f"{path}: não consegui apagar {key}; nada foi alterado")
            result = result[: match.start()] + result[match.end():]
            removed += 1

        changed = 0
        for key, values in CHANGED.items():
            value = values[position]
            if current.get(key) == value:
                continue
            if key not in current:
                sys.exit(f"{path}: falta {key}; nada foi alterado")
            encoded = json.dumps(value, ensure_ascii=False)
            result, count = line_of(key).subn(
                lambda m: m.group(1) + encoded + m.group(2) + m.group(3), result
            )
            if count != 1:
                sys.exit(f"{path}: não consegui trocar {key}; nada foi alterado")
            changed += 1

        added = [
            f'  "{key}": {json.dumps(values[position], ensure_ascii=False)}'
            for key, values in NEW.items()
            if key not in current
        ]
        if added:
            head = result.rstrip()
            if not head.endswith("}"):
                sys.exit(f"{path}: não termina com '}}'")
            head = head[:-1].rstrip()
            result = head + (",\n" + ",\n".join(added) + "\n}\n").replace("\n", newline)
        json.loads(result)  # só grava se continuar sendo JSON válido
        results.append((path, text, result, len(added), removed, changed))
    for path, text, result, added, removed, changed in results:
        if result != text:
            path.write_bytes(result.encode("utf-8"))
        print(f"{path.name}: +{added} chaves, -{removed} chaves, {changed} textos trocados")


if __name__ == "__main__":
    main()
