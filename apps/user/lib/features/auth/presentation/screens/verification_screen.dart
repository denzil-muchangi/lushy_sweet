import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared/shared.dart';
import '../widgets/verification_status_header.dart';
import '../widgets/verification_benefit_item.dart';
import '../widgets/verification_step_tile.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final _picker = ImagePicker();
  final _verificationService = SharedVerificationService();
  final _authService = SharedAuthService();
  final _storageService = SharedStorageService();

  XFile? _idImage;
  XFile? _selfieImage;
  bool _isLoading = false;

  Future<void> _pickImage(bool isId) async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
      maxHeight: 1600,
    );
    if (image != null) {
      setState(() {
        if (isId) {
          _idImage = image;
        } else {
          _selfieImage = image;
        }
      });
    }
  }

  Future<void> _submit() async {
    if (_idImage == null || _selfieImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload both ID and Selfie')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = _authService.currentUser;
      if (user == null) {
        throw Exception("User not logged in");
      }

      final idUrl = await _storageService.uploadImages([_idImage!], 'verifications/${user.uid}/id');
      final selfieUrl = await _storageService.uploadImages([_selfieImage!], 'verifications/${user.uid}/selfie');

      final request = VerificationRequestModel(
        id: user.uid,
        userId: user.uid,
        userName: user.displayName ?? user.email ?? 'Unknown User',
        idImageUrl: idUrl.first,
        selfieImageUrl: selfieUrl.first,
        createdAt: DateTime.now(),
      );

      await _verificationService.submitVerificationRequest(request);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Verification request submitted!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text('Please login')));

    return StreamBuilder<VerificationRequestModel?>(
      stream: _verificationService.getRequestForUser(user.uid),
      builder: (context, snapshot) {
        final request = snapshot.data;
        final isPending = request?.status == VerificationStatus.pending;
        final isApproved = request?.status == VerificationStatus.approved;
        final isRejected = request?.status == VerificationStatus.rejected;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(
              'VERIFICATION',
              style: GoogleFonts.cinzel(
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          body: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VerificationStatusHeader(status: request?.status),
                    const SizedBox(height: 32),
                    if (isRejected && request?.rejectionReason != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, color: Colors.red),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Rejected: ${request!.rejectionReason}',
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    const Text(
                      'Why verify your profile?',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    const VerificationBenefitItem(
                      icon: Icons.verified_user_outlined,
                      title: 'Build Trust',
                      subtitle: 'Verified profiles get 3x more views and messages.',
                    ),
                    const VerificationBenefitItem(
                      icon: Icons.trending_up,
                      title: 'Priority Ranking',
                      subtitle: 'Appear higher in search results and discovery feeds.',
                    ),
                    const VerificationBenefitItem(
                      icon: Icons.badge_outlined,
                      title: 'Exclusive Badge',
                      subtitle: 'Get a blue verification checkmark on your profile.',
                    ),
                    const SizedBox(height: 40),
                    const Text(
                      'Verification Steps',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: isPending || isApproved ? null : () => _pickImage(true),
                      child: VerificationStepTile(
                        step: '1',
                        title: 'ID Verification',
                        subtitle: _idImage != null ? 'Image selected' : 'Upload a clear photo of your Passport or ID.',
                        status: isApproved ? 'Approved' : (isPending ? 'Pending' : (_idImage != null ? 'Selected' : 'Required')),
                        isDone: isApproved || isPending || _idImage != null,
                      ),
                    ),
                    GestureDetector(
                      onTap: isPending || isApproved ? null : () => _pickImage(false),
                      child: VerificationStepTile(
                        step: '2',
                        title: 'Live Selfie',
                        subtitle: _selfieImage != null ? 'Image selected' : 'Take a selfie holding a piece of paper with today\'s date.',
                        status: isApproved ? 'Approved' : (isPending ? 'Pending' : (_selfieImage != null ? 'Selected' : 'Required')),
                        isDone: isApproved || isPending || _selfieImage != null,
                      ),
                    ),
                    const SizedBox(height: 40),
                    if (!isPending && !isApproved)
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE2B259),
                          foregroundColor: Colors.black,
                          minimumSize: const Size(double.infinity, 56),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _isLoading ? null : _submit,
                        child: Text(
                          _isLoading ? 'SUBMITTING...' : (isRejected ? 'RE-SUBMIT VERIFICATION' : 'START VERIFICATION'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    if (isPending)
                      const Center(
                        child: Text(
                          'Your verification is being reviewed by our team.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
              if (_isLoading)
                Container(
                  color: Colors.black54,
                  child: const Center(child: CircularProgressIndicator()),
                ),
            ],
          ),
        );
      },
    );
  }
}
