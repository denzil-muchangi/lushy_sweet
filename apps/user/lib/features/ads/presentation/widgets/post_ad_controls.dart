import 'package:flutter/material.dart';

class PostAdControls extends StatelessWidget {
  final int currentStep;
  final VoidCallback? onContinue;
  final VoidCallback? onCancel;
  final bool isLoading;

  const PostAdControls({
    super.key,
    required this.currentStep,
    this.onContinue,
    this.onCancel,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE2B259),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: isLoading ? null : onContinue,
              child: Text(
                currentStep == 2 ? 'SUBMIT' : 'CONTINUE',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          if (currentStep > 0) ...[
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Colors.white24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: isLoading ? null : onCancel,
                child: const Text('BACK', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
