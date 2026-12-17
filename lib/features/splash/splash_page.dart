import 'dart:async';

import 'package:flutter/material.dart';
import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/app/app_version.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/app/navigation.dart';
import 'package:prifono_caa/app/theme/brand_tokens.dart';
import 'package:prifono_caa/features/about/privox_mark.dart';
import 'package:prifono_caa/features/boards/presentation/boards_list_page.dart';
import 'package:prifono_caa/features/tutorial/presentation/tutorial_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  static const Duration _fullDuration = Duration(milliseconds: 2400);
  static const Duration _reducedDuration = Duration(milliseconds: 800);

  /// A marca termina de se desenhar aos 85% e fica parada até o fim, para a
  /// pessoa ver o selo completo antes de a splash sumir.
  static const Interval _markInterval = Interval(0, 0.85);
  static const Interval _textInterval =
      Interval(0.7, 1, curve: Curves.easeIn);

  // `preserve`: com "reduzir movimento" a splash dura 800 ms de propósito
  // (marca completa e parada). O padrão (`normal`) encurtaria esses 800 ms
  // para uma fração e a splash sumiria num piscar.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
  );

  bool _started = false;
  bool _navigated = false;
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // MediaQuery só pode ser lido aqui (não no initState). Rodamos uma vez.
    if (_started) return;
    _started = true;

    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _controller
      ..duration = _reduceMotion ? _reducedDuration : _fullDuration
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _goHome();
      })
      ..forward();
  }

  void _goHome() {
    if (_navigated || !mounted) return;
    _navigated = true;
    final navigator = Navigator.of(context);
    final settings = AppScope.of(context).settings;
    // Primeiro uso: o tutorial vem antes da lista, e pode ser pulado (ADR-069).
    if (settings.shouldShowTutorial) {
      navigator.pushReplacement<void, void>(
        fadeRoute<void>(
          TutorialPage(
            firstRun: true,
            onDone: () {
              unawaited(settings.markTutorialSeen());
              navigator.pushReplacement<void, void>(
                fadeRoute<void>(const BoardsListPage()),
              );
            },
          ),
        ),
      );
      return;
    }
    navigator.pushReplacement<void, void>(
      fadeRoute<void>(const BoardsListPage()),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      // Versão discreta no rodapé (E15-3). Fora do leitor de tela: ele já
      // lê o nome do app e a ação de pular; a versão está nos Ajustes.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: ExcludeSemantics(
            child: Text(
              'v$appVersionName',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
      // Um nó só para o leitor de tela: nome do app + ação de pular. O
      // GestureDetector fica sem semântica própria (excludeSemantics).
      body: Semantics(
        label: l10n.appName,
        hint: l10n.splashSkipHint,
        image: true,
        onTap: _goHome,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _goHome, // toque em qualquer lugar pula a splash
          child: Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = _reduceMotion ? 1.0 : _controller.value;
                final markProgress =
                    _reduceMotion ? 1.0 : _markInterval.transform(t);
                final textOpacity =
                    _reduceMotion ? 1.0 : _textInterval.transform(t);
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PrivoxMark(
                      size: 160,
                      progress: markProgress,
                      pinkColor: BrandColors.rosa,
                      blueColor: BrandColors.azul,
                    ),
                    const SizedBox(height: 24),
                    Opacity(
                      opacity: textOpacity,
                      child: Text(
                        l10n.appName,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
