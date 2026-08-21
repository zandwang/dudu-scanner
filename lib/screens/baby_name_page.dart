import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/baby_name_store.dart';
import '../theme/app_theme.dart';

class BabyNamePage extends StatefulWidget {
  const BabyNamePage({
    required this.onSave,
    this.initialName,
    this.onCancel,
    super.key,
  });

  final String? initialName;
  final Future<void> Function(String name) onSave;
  final VoidCallback? onCancel;

  @override
  State<BabyNamePage> createState() => _BabyNamePageState();
}

class _BabyNamePageState extends State<BabyNamePage> {
  late final TextEditingController _controller;
  String? _errorText;
  bool _isSaving = false;

  bool get _isEditing => widget.initialName != null;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = normalizeBabyName(_controller.text);
    if (name == null) {
      setState(() => _errorText = '请输入宝宝名称');
      return;
    }

    setState(() {
      _errorText = null;
      _isSaving = true;
    });
    try {
      await widget.onSave(name);
    } on Object {
      if (!mounted) return;
      setState(() {
        _errorText = '保存失败，请重试';
        _isSaving = false;
      });
      return;
    }
    if (mounted) setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _isEditing
          ? AppBar(
              leading: IconButton(
                key: const Key('cancel-name-edit-button'),
                onPressed: widget.onCancel,
                tooltip: '取消',
                icon: const Icon(Icons.close_rounded),
              ),
              title: const Text('修改宝宝名称'),
            )
          : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!_isEditing) ...[
                      const _BrandMark(),
                      const SizedBox(height: 28),
                    ],
                    Text(
                      _isEditing ? '宝宝叫什么？' : '先告诉我宝宝的名字',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '这个名字只会保存在当前手机中',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 28),
                    TextField(
                      key: const Key('baby-name-field'),
                      controller: _controller,
                      autofocus: !_isEditing,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.name],
                      maxLength: 12,
                      inputFormatters: [LengthLimitingTextInputFormatter(12)],
                      decoration: InputDecoration(
                        labelText: '宝宝名称',
                        hintText: '例如：李明明',
                        errorText: _errorText,
                        counterText: '',
                        prefixIcon: const Icon(Icons.child_care_rounded),
                      ),
                      onChanged: (_) {
                        if (_errorText != null) {
                          setState(() => _errorText = null);
                        }
                      },
                      onSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      key: const Key('save-name-button'),
                      onPressed: _isSaving ? null : _submit,
                      icon: _isSaving
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.arrow_forward_rounded),
                      label: Text(_isEditing ? '保存名称' : '进入扫描仪'),
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      '仅供家庭娱乐，不作医学诊断',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF74878A), fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.mint,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.document_scanner_rounded,
            color: AppColors.tealDark,
            size: 30,
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Text(
            '肚肚扫描仪',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
