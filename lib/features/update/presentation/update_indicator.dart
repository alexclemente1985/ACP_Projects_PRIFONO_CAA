import 'package:flutter/material.dart';
import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';

/// Sinal de "há versão nova" no cabeçalho, só no modo de uso (ADR-075). Não
/// atualiza nada: tocar apenas explica que a atualização é feita na edição,
/// onde quem decide é a faixa (`UpdateBanner`).
class UpdateIndicator extends StatelessWidget {
  const UpdateIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([scope.updates, scope.editMode]),
      builder: (context, _) {
        if (scope.editMode.isEditing || !scope.updates.hasUpdate) {
          return const SizedBox.shrink();
        }
        final message = AppLocalizations.of(context).updateIndicator;
        return Tooltip(
          message: message,
          triggerMode: TooltipTriggerMode.tap,
          // O leitor de tela lê o rótulo do ícone; sem isto leria duas vezes.
          excludeFromSemantics: true,
          child: SizedBox.square(
            dimension: kMinInteractiveDimension,
            child: Center(
              child: Badge(
                child: Icon(Icons.system_update, semanticLabel: message),
              ),
            ),
          ),
        );
      },
    );
  }
}
