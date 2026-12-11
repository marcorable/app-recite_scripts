part of 'reading_view.dart';

final class _RunningSession extends StatelessWidget {
  const _RunningSession({
    required this.state,
    required this.reduceMotion,
    required this.onMoveBack,
  });

  final ReadingSessionState state;
  final bool reduceMotion;
  final Future<void> Function() onMoveBack;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            _ReadingStatus(state: state),
            Expanded(
              child: _ReadingScript(state: state, reduceMotion: reduceMotion),
            ),
          ],
        ),
        Positioned(
          right: AppSpacing.spacing16,
          bottom: AppSpacing.spacing16,
          child: _MoveBackAction(
            canMoveBack: (state.currentWordIndex ?? 0) > 0,
            onMoveBack: onMoveBack,
          ),
        ),
      ],
    );
  }
}

final class _ReadingStatus extends StatelessWidget {
  const _ReadingStatus({required this.state});

  final ReadingSessionState state;

  @override
  Widget build(BuildContext context) {
    final showsRecognition = state.status == ReadingSessionStatus.running;
    final isListening =
        state.recognitionStatus == ReadingRecognitionStatus.listening;
    final recognitionText = isListening ? '듣는 중' : '마이크 준비 중';
    final repetitionText =
        '${state.currentRepetition}/${state.totalRepetitions}회';
    final elapsedText = _formatElapsed(state.elapsed);
    final defaultStyle = DefaultTextStyle.of(context).style;
    final statusStyle = defaultStyle.merge(
      CupertinoTheme.of(context).textTheme.textStyle
          .copyWith(fontWeight: AppTypography.weightSemibold),
    );
    final elapsedStyle = defaultStyle.merge(
      CupertinoTheme.of(context).textTheme.textStyle
          .copyWith(color: CupertinoColors.secondaryLabel),
    );
    final repetitionStatus = Semantics(
      label:
          '현재 ${state.currentRepetition}회차, 전체 ${state.totalRepetitions}회, ${state.totalRepetitions - state.currentRepetition}회 남음',
      excludeSemantics: true,
      child: Text(
        repetitionText,
        key: const Key('reading-repetition-status'),
        style: statusStyle,
      ),
    );
    final elapsedStatus = Semantics(
      label: _elapsedSemantics(state.elapsed),
      excludeSemantics: true,
      child: Text(
        elapsedText,
        key: const Key('reading-elapsed-time'),
        style: elapsedStyle,
      ),
    );
    final recognitionStatus = Semantics(
      label: '마이크 상태, $recognitionText',
      liveRegion: true,
      excludeSemantics: true,
      child: Row(
        key: const Key('reading-recognition-status'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isListening ? CupertinoIcons.mic_fill : CupertinoIcons.mic,
            size: AppSize.iconSmall,
            color: isListening
                ? AppColors.foregroundBrandPrimary
                : CupertinoColors.secondaryLabel,
          ),
          const SizedBox(width: AppSpacing.spacing08),
          Flexible(child: Text(recognitionText, style: statusStyle)),
        ],
      ),
    );
    final progressStatus = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (state.showsRepetition) ...[
          repetitionStatus,
          const SizedBox(width: AppSpacing.spacing12),
        ],
        elapsedStatus,
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.spacing16,
        AppSpacing.spacing12,
        AppSpacing.spacing16,
        AppSpacing.spacing08,
      ),
      child: AppGlassSurface(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSize.controlStatusBar,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final textScaler = MediaQuery.textScalerOf(context);
              final direction = Directionality.of(context);
              double textWidth(String text, TextStyle style) {
                final painter = TextPainter(
                  text: TextSpan(text: text, style: style),
                  textDirection: direction,
                  textScaler: textScaler,
                  maxLines: 1,
                )..layout();
                final width = painter.width;
                painter.dispose();
                return width;
              }

              final requiredWidth =
                  (showsRecognition
                      ? AppSize.iconSmall +
                            AppSpacing.spacing08 +
                            textWidth(recognitionText, statusStyle) +
                            AppSpacing.spacing12
                      : 0) +
                  (state.showsRepetition
                      ? textWidth(repetitionText, statusStyle) +
                            AppSpacing.spacing12
                      : 0) +
                  textWidth(elapsedText, elapsedStyle) +
                  AppSpacing.spacing08;
              if (requiredWidth > constraints.maxWidth) {
                return Column(
                  key: const Key('reading-status-stacked'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (showsRecognition)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: recognitionStatus,
                      ),
                    if (state.showsRepetition) ...[
                      if (showsRecognition)
                        const SizedBox(height: AppSpacing.spacing08),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: repetitionStatus,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.spacing08),
                    Align(
                      alignment: Alignment.centerRight,
                      child: elapsedStatus,
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  if (showsRecognition) recognitionStatus,
                  const Spacer(),
                  progressStatus,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

final class _MoveBackAction extends StatelessWidget {
  const _MoveBackAction({required this.canMoveBack, required this.onMoveBack});

  final bool canMoveBack;
  final Future<void> Function() onMoveBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: AppSize.controlMoveBack,
      child: AppGlassSurface(
        padding: const EdgeInsets.all(AppSpacing.spacing08),
        child: Semantics(
          button: true,
          enabled: canMoveBack,
          onTap: canMoveBack ? () => unawaited(onMoveBack()) : null,
          label: canMoveBack ? '한 어절 뒤로' : '한 어절 뒤로, 첫 어절에서는 더 이상 이동할 수 없음',
          excludeSemantics: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints.tightFor(
              width: AppSize.controlStatusBar,
              height: AppSize.controlStatusBar,
            ),
            child: DecoratedBox(
              key: const Key('reading-move-back-action-background'),
              decoration: const BoxDecoration(
                color: AppColors.backgroundBrandWeak,
                borderRadius: AppRadius.full,
              ),
              child: CupertinoButton(
                key: const Key('reading-move-back-button'),
                padding: EdgeInsets.zero,
                onPressed: canMoveBack ? onMoveBack : null,
                child: Icon(
                  CupertinoIcons.arrow_uturn_left,
                  key: const Key('reading-move-back-icon'),
                  color: canMoveBack
                      ? AppColors.foregroundBrandPrimary
                      : AppColors.foregroundCommonQuaternary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
