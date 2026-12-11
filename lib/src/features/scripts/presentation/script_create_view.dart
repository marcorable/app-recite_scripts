import 'package:flutter/cupertino.dart';
import 'package:maltto/src/features/scripts/presentation/script_create_view_model.dart';
import 'package:maltto/src/features/scripts/presentation/script_navigation_actions.dart';
import 'package:maltto/src/shared/design/app_tokens.dart';

final class ScriptCreateView extends StatefulWidget {
  const ScriptCreateView({required this.viewModel, super.key});

  final ScriptCreateViewModel viewModel;

  @override
  State<ScriptCreateView> createState() => _ScriptCreateViewState();
}

final class _ScriptCreateViewState extends State<ScriptCreateView> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _titleFocusNode = FocusNode();
  final _bodyFocusNode = FocusNode();

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _titleFocusNode.dispose();
    _bodyFocusNode.dispose();
    widget.viewModel.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final saved = await widget.viewModel.save(
      title: _titleController.text,
      body: _bodyController.text,
    );
    if (!mounted) return;
    if (!saved) {
      if (widget.viewModel.titleError != null) {
        _titleFocusNode.requestFocus();
      } else if (widget.viewModel.bodyError != null) {
        _bodyFocusNode.requestFocus();
      }
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final cancelButton = ScriptNavigationBarButton(
      key: const Key('script-create-cancel-button'),
      semanticLabel: '대본 추가 취소',
      onPressed: () => Navigator.of(context).pop(),
      child: const Text('취소'),
    );
    final saveButton = AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, child) => ScriptNavigationBarButton(
        key: const Key('script-create-save-button'),
        semanticLabel: '대본 저장',
        onPressed: widget.viewModel.isSaving ? null : _save,
        child: widget.viewModel.isSaving
            ? const CupertinoActivityIndicator()
            : const Text('저장'),
      ),
    );
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        automaticallyImplyLeading: false,
        middle: const Text('대본 추가'),
        leading: cancelButton,
        trailing: saveButton,
      ),
      child: SafeArea(
        child: AnimatedBuilder(
          animation: widget.viewModel,
          builder: (context, child) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.spacing16,
                AppSpacing.spacing24,
                AppSpacing.spacing16,
                AppSpacing.spacing32,
              ),
              children: [
                _FieldLabel(
                  label: '제목',
                  child: Semantics(
                    textField: true,
                    label: '제목',
                    child: CupertinoTextField(
                      key: const Key('script-title-field'),
                      controller: _titleController,
                      focusNode: _titleFocusNode,
                      placeholder: '제목을 입력하세요',
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) => _bodyFocusNode.requestFocus(),
                      padding: const EdgeInsets.all(AppSpacing.spacing12),
                      clearButtonMode: OverlayVisibilityMode.editing,
                    ),
                  ),
                ),
                if (widget.viewModel.titleError case final error?)
                  _ValidationMessage(message: error),
                const SizedBox(height: AppSpacing.spacing24),
                _FieldLabel(
                  label: '본문',
                  child: Semantics(
                    textField: true,
                    label: '본문',
                    child: CupertinoTextField(
                      key: const Key('script-body-field'),
                      controller: _bodyController,
                      focusNode: _bodyFocusNode,
                      placeholder: '읽을 내용을 입력하세요',
                      minLines: 10,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      padding: const EdgeInsets.all(AppSpacing.spacing12),
                    ),
                  ),
                ),
                if (widget.viewModel.bodyError case final error?)
                  _ValidationMessage(message: error),
                if (widget.viewModel.saveError case final error?) ...[
                  const SizedBox(height: AppSpacing.spacing24),
                  Semantics(
                    liveRegion: true,
                    child: _ValidationMessage(message: error),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

final class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: CupertinoColors.secondaryLabel),
        ),
        const SizedBox(height: AppSpacing.spacing08),
        child,
      ],
    );
  }
}

final class _ValidationMessage extends StatelessWidget {
  const _ValidationMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.spacing08),
      child: Text(
        message,
        style: const TextStyle(
          color: AppColors.foregroundAccentNegativePrimary,
        ),
      ),
    );
  }
}
