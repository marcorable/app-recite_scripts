import 'package:flutter/cupertino.dart';
import 'package:maltto/src/shared/design/app_tokens.dart';

/// 상단 바 안의 버튼. Flutter가 [CupertinoNavigationBar]의 자기 버튼을
/// 그리는 방식대로 여백 0, SDK 기본 최소 크기(44×44)로 둔다.
final class ScriptNavigationBarButton extends StatelessWidget {
  const ScriptNavigationBarButton({
    required this.semanticLabel,
    required this.onPressed,
    required this.child,
    this.semanticHint,
    super.key,
  });

  final String semanticLabel;
  final String? semanticHint;
  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel,
      hint: semanticHint,
      onTap: onPressed,
      excludeSemantics: true,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        child: child,
      ),
    );
  }
}

final class ScriptNavigationButton extends StatelessWidget {
  const ScriptNavigationButton({
    required this.semanticLabel,
    required this.onPressed,
    required this.child,
    this.contentOffset = Offset.zero,
    super.key,
  });

  final String semanticLabel;
  final VoidCallback? onPressed;
  final Widget child;
  final Offset contentOffset;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel,
      onTap: onPressed,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: AppTargets.preferredConstraints,
        child: CupertinoButton(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.medium),
          onPressed: onPressed,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: contentOffset.dx.abs(),
              vertical: contentOffset.dy.abs(),
            ),
            child: Transform.translate(offset: contentOffset, child: child),
          ),
        ),
      ),
    );
  }
}

final class ScriptNavigationActionOverlay extends StatelessWidget {
  const ScriptNavigationActionOverlay({required this.trailing, super.key});

  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Align(
        alignment: AlignmentDirectional.topEnd,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(end: AppSpacing.large),
          child: trailing,
        ),
      ),
    );
  }
}
