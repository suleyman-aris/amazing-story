import 'package:flutter/material.dart';

import '../gemini/gemini_client.dart';
import '../services.dart';
import '../theme/app_colors.dart';

/// Settings → "Hikaye üretimi" (PRD §7.8): masked Gemini API key with
/// show/hide and saved status. Saving checks the key with Google and
/// picks a model the key can use.
class ApiKeySection extends StatefulWidget {
  const ApiKeySection({super.key});

  @override
  State<ApiKeySection> createState() => _ApiKeySectionState();
}

class _ApiKeySectionState extends State<ApiKeySection> {
  final _controller = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  bool _saved = false;
  String? _model;
  String? _message;
  bool _messageIsError = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final key = await apiKeys.readKey();
    final model = await apiKeys.readModel();
    if (!mounted) return;
    setState(() {
      _saved = key != null;
      _model = model;
      _controller.text = key ?? '';
    });
  }

  Future<void> _save() async {
    final key = _controller.text.trim();
    if (key.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final model = GeminiClient.pickModel(await gemini.listModels(key));
      if (model == null) {
        throw GeminiException(GeminiErrorKind.server, 'no usable model');
      }
      await apiKeys.saveKey(key);
      await apiKeys.saveModel(model);
      _saved = true;
      _model = model;
      _show('Anahtar kaydedildi.', error: false);
      storyPool.fill();
    } on GeminiException catch (e) {
      _show(switch (e.kind) {
        GeminiErrorKind.invalidKey => 'Anahtar geçersiz. AI Studio\'dan kopyaladığın anahtarı kontrol et.',
        GeminiErrorKind.network => 'İnternet gerekiyor. Bağlanınca tekrar dene.',
        GeminiErrorKind.quota => 'Limit dolu, biraz sonra tekrar dene.',
        _ => 'Anahtar doğrulanamadı (${e.detail}).',
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    await apiKeys.deleteKey();
    _controller.clear();
    setState(() => _saved = false);
    _show('Anahtar silindi.', error: false);
  }

  void _show(String message, {bool error = true}) {
    if (!mounted) return;
    setState(() {
      _message = message;
      _messageIsError = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(child: Text('Gemini API anahtarı')),
                Icon(
                  _saved ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                  size: 18,
                  color: _saved ? AppColors.learned : AppColors.textMuted,
                ),
                const SizedBox(width: 6),
                Text(
                  _saved ? 'Kayıtlı' : 'Girilmedi',
                  style: text.bodySmall?.copyWith(
                    color: _saved ? AppColors.learned : AppColors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              obscureText: _obscure,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                hintText: 'Anahtarı buraya yapıştır',
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: AppColors.divider),
                ),
                suffixIcon: IconButton(
                  tooltip: _obscure ? 'Göster' : 'Gizle',
                  icon: Icon(_obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Anahtarı Google AI Studio\'dan (aistudio.google.com) '
              'ücretsiz alabilirsin. Sadece bu cihazda, güvenli depoda saklanır.'
              '${_model != null && _saved ? '\nModel: $_model' : ''}',
              style: text.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
            if (_message != null) ...[
              const SizedBox(height: 8),
              Text(
                _message!,
                style: text.bodySmall?.copyWith(
                  color: _messageIsError ? AppColors.reinforcing : AppColors.learned,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                if (_saved)
                  TextButton(
                    onPressed: _busy ? null : _delete,
                    style: TextButton.styleFrom(
                        foregroundColor: AppColors.textSecondary),
                    child: const Text('Sil'),
                  ),
                const Spacer(),
                OutlinedButton(
                  onPressed: _busy ? null : _save,
                  child: _busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Kaydet ve doğrula'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
