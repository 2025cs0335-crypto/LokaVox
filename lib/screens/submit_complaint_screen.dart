import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/theme.dart';

class SubmitComplaintScreen extends StatefulWidget {
  const SubmitComplaintScreen({super.key});

  @override
  State<SubmitComplaintScreen> createState() => _SubmitComplaintScreenState();
}

class _SubmitComplaintScreenState extends State<SubmitComplaintScreen> {
  final _textController = TextEditingController();
  String _voiceText = '';
  bool _isListening = false;
  bool _isSubmitting = false;
  bool _hasImage = false;
  String _selectedLanguage = 'English (India)';

  static const Map<String, String> _supportedLocales = {
    'English (India)': 'en_IN',
    'Tamil': 'ta_IN',
    'Hindi': 'hi_IN',
    'Telugu': 'te_IN',
    'Kannada': 'kn_IN',
  };

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _toggleVoice() {
    setState(() {
      _isListening = !_isListening;
      if (!_isListening && _voiceText.isEmpty) {
        _voiceText = 'Anna road la romba periya pothole iruku, car damage aagiduchi';
        _textController.text = _voiceText;
      }
    });

    if (!_isListening) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('🎤 Voice captured! (Demo: using sample Tanglish text)'),
          backgroundColor: AppTheme.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  void _pickImage() {
    setState(() => _hasImage = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('📸 Image selected! (Demo mode)'),
        backgroundColor: AppTheme.secondary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _submit() async {
    if (_textController.text.trim().isEmpty && !_hasImage) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a complaint or add a photo')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(seconds: 2)); // Simulate processing
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    showDialog(
      context: context,
      builder: (_) => const _SuccessDialog(),
    );

    _textController.clear();
    setState(() {
      _hasImage = false;
      _voiceText = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report an Issue'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedLanguage,
                dropdownColor: AppTheme.bgCard,
                style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13),
                items: _supportedLocales.keys
                    .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedLanguage = v!),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Text Input
            _SectionLabel(label: '📝 Describe Your Issue', hint: 'Type in any language'),
            const SizedBox(height: 10),
            TextField(
              controller: _textController,
              maxLines: 5,
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16, height: 1.5),
              decoration: const InputDecoration(
                hintText: 'e.g. "Romba periya pothole iruku anna road la"\nor "Yaar yahan bahut kachra hai"',
                alignLabelWithHint: true,
              ),
            ).animate().fadeIn(delay: 100.ms),

            const SizedBox(height: 24),

            // Voice Input
            _SectionLabel(label: '🎤 Voice Input', hint: 'Speak in your language'),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: _toggleVoice,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _isListening
                      ? AppTheme.primary.withOpacity(0.15)
                      : AppTheme.bgCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _isListening ? AppTheme.primary : const Color(0xFF2A2A4A),
                    width: _isListening ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _isListening ? AppTheme.primary : AppTheme.bgSurface,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isListening ? Icons.stop : Icons.mic,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isListening ? '🔴 Listening...' : 'Tap to speak',
                            style: TextStyle(
                              color: _isListening ? AppTheme.primary : AppTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          if (_voiceText.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              _voiceText,
                              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(delay: 200.ms),

            const SizedBox(height: 24),

            // Image Input
            _SectionLabel(label: '📸 Add Photo', hint: 'Optional – shows the issue'),
            const SizedBox(height: 10),
            Row(
              children: [
                _ImageButton(icon: Icons.camera_alt_outlined, label: 'Camera', onTap: _pickImage),
                const SizedBox(width: 12),
                _ImageButton(icon: Icons.photo_library_outlined, label: 'Gallery', onTap: _pickImage),
              ],
            ).animate().fadeIn(delay: 300.ms),

            if (_hasImage) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                height: 180,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.bgSurface, AppTheme.bgCard],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
                ),
                child: Stack(
                  children: [
                    const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.image, size: 48, color: AppTheme.primary),
                          SizedBox(height: 8),
                          Text('📸 Photo attached',
                            style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 8, right: 8,
                      child: GestureDetector(
                        onTap: () => setState(() => _hasImage = false),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.black54, shape: BoxShape.circle),
                          child: const Icon(Icons.close, color: Colors.white, size: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.secondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.secondary.withOpacity(0.3)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.auto_awesome, color: AppTheme.secondary, size: 18),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'AI Analysis: Severe pothole observed on road surface, approximately 2 feet wide. Safety hazard for vehicles and pedestrians.',
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, height: 1.5),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(),
            ],

            const SizedBox(height: 32),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  disabledBackgroundColor: AppTheme.primary.withOpacity(0.5),
                ),
                child: _isSubmitting
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(width: 20, height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                          SizedBox(width: 12),
                          Text('AI Processing...', style: TextStyle(fontSize: 16)),
                        ],
                      )
                    : const Text('🚀 Submit Complaint', style: TextStyle(fontSize: 16)),
              ),
            ).animate().fadeIn(delay: 400.ms),

            const SizedBox(height: 16),
            const Center(
              child: Text(
                '✓ AI will auto-detect language & route to department',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final String hint;
  const _SectionLabel({required this.label, required this.hint});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: const TextStyle(
          color: AppTheme.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
        const SizedBox(width: 8),
        Text(hint, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      ],
    );
  }
}

class _ImageButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ImageButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF2A2A4A)),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppTheme.primary, size: 28),
              const SizedBox(height: 6),
              Text(label, style: const TextStyle(
                color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuccessDialog extends StatelessWidget {
  const _SuccessDialog();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.bgCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [AppTheme.primary, AppTheme.secondary]),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, color: Colors.white, size: 40),
          ).animate().scale(curve: Curves.elasticOut),
          const SizedBox(height: 20),
          const Text('Complaint Submitted!',
            style: TextStyle(color: AppTheme.textPrimary, fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text(
            'Your issue has been AI-analyzed and routed to the correct department.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 14, height: 1.5)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.bgSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('📋 AI Summary:', style: TextStyle(
                  color: AppTheme.primary, fontSize: 12, fontWeight: FontWeight.w700)),
                SizedBox(height: 6),
                Text('• Issue: Pothole on road\n• Dept: Roads & Infrastructure\n• Priority: Medium\n• Status: Pending review',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, height: 1.6)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text('If similar issues exist, your vote has increased their priority.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.secondary, fontSize: 12)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('View in Feed'),
          ),
        ],
      ),
    );
  }
}
