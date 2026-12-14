import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/base_url_provider.dart';
import '../network/api_client.dart';

/// Displays the Server Setup / Backend Configuration dialog.
/// If [barrierDismissible] is false, user cannot dismiss without saving a valid URL.
Future<void> showServerConfigDialog(
  BuildContext context, {
  bool barrierDismissible = true,
}) {
  return showDialog(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (context) => ServerConfigDialog(
      barrierDismissible: barrierDismissible,
    ),
  );
}

class ServerConfigDialog extends ConsumerStatefulWidget {
  final bool barrierDismissible;

  const ServerConfigDialog({
    super.key,
    this.barrierDismissible = true,
  });

  @override
  ConsumerState<ServerConfigDialog> createState() => _ServerConfigDialogState();
}

class _ServerConfigDialogState extends ConsumerState<ServerConfigDialog> {
  late final TextEditingController _controller;
  bool _isTesting = false;
  String? _statusMessage;
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: ref.read(baseUrlProvider));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<bool> _testConnection(String candidateUrl) async {
    final sanitized = BaseUrlNotifier.sanitizeUrl(candidateUrl);
    if (!sanitized.startsWith('https://') ||
        Uri.tryParse(sanitized)?.host.isEmpty != false ||
        Uri.parse(sanitized).origin != sanitized) {
      setState(() {
        _statusMessage = 'Enter an HTTPS server address without a path';
        _isSuccess = false;
      });
      return false;
    }

    setState(() {
      _isTesting = true;
      _statusMessage = null;
    });

    try {
      final dio = createIngestDio(baseUrl: sanitized);
      final response = await dio.get('/api/sources');
      final ok = response.statusCode == 200 && response.data is List;
      if (mounted) {
        setState(() {
          _isTesting = false;
          _isSuccess = ok;
          _statusMessage = ok
              ? 'Connected successfully!'
              : 'Server returned status ${response.statusCode}';
        });
      }
      return ok;
    } catch (e) {
      if (mounted) {
        setState(() {
          _isTesting = false;
          _isSuccess = false;
          _statusMessage =
              'Connection failed: ${e is DioException ? (e.message ?? 'Timeout/Unreachable') : e}';
        });
      }
      return false;
    }
  }

  Future<void> _saveAndApply() async {
    final newUrl = _controller.text.trim();
    final sanitized = BaseUrlNotifier.sanitizeUrl(newUrl);

    if (!sanitized.startsWith('https://') ||
        Uri.tryParse(sanitized)?.host.isEmpty != false ||
        Uri.parse(sanitized).origin != sanitized) {
      setState(() {
        _statusMessage = 'Enter an HTTPS server address without a path';
        _isSuccess = false;
      });
      return;
    }

    await ref.read(baseUrlNotifierProvider.notifier).setBaseUrl(sanitized);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved Server URL: $sanitized'),
          duration: const Duration(seconds: 2),
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeBaseUrl = ref.watch(baseUrlProvider);

    return PopScope(
      canPop: widget.barrierDismissible,
      child: AlertDialog(
        backgroundColor: const Color(0xFF141414),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF2A2A2A)),
        ),
        title: Row(
          children: const [
            Icon(Icons.dns_rounded, color: Color(0xFF6C63FF), size: 24),
            SizedBox(width: 10),
            Text(
              'Server Configuration',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter the HTTPS address of your trusted server.',
                style: TextStyle(fontSize: 13, color: Colors.white70),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                style: const TextStyle(fontSize: 14, color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'https://xxx.trycloudflare.com',
                  hintStyle:
                      const TextStyle(color: Colors.white30, fontSize: 13),
                  filled: true,
                  fillColor: const Color(0xFF1E1E1E),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFF333333)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFF6C63FF)),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear,
                        size: 18, color: Colors.white54),
                    onPressed: () => _controller.clear(),
                  ),
                ),
              ),
              if (_statusMessage != null) ...[
                const SizedBox(height: 10),
                Text(
                  _statusMessage!,
                  style: TextStyle(
                    fontSize: 12,
                    color: _isSuccess
                        ? const Color(0xFF81C784)
                        : const Color(0xFFE57373),
                  ),
                ),
              ],
              if (activeBaseUrl.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'ACTIVE URL',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.1,
                    color: Colors.white54,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0A0A),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFF222222)),
                  ),
                  child: SelectableText(
                    activeBaseUrl,
                    style: const TextStyle(
                      fontSize: 12,
                      fontFamily: 'monospace',
                      color: Color(0xFF81C784),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        actionsPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
        actions: [
          if (widget.barrierDismissible)
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child:
                  const Text('Cancel', style: TextStyle(color: Colors.white54)),
            ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white70,
              side: const BorderSide(color: Color(0xFF444444)),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed:
                _isTesting ? null : () => _testConnection(_controller.text),
            child: _isTesting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Color(0xFF6C63FF)),
                  )
                : const Text('Test'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: _saveAndApply,
            child: const Text('Save & Apply'),
          ),
        ],
      ),
    );
  }
}

/// Backwards compatibility alias for existing callers
Future<void> showCloudflareConfigDialog(BuildContext context) =>
    showServerConfigDialog(context);
