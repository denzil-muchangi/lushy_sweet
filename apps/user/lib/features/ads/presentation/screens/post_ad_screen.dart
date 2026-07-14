import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared/shared.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../../logic/providers/user_provider.dart';
import '../widgets/details_step.dart';
import '../widgets/photos_step.dart';
import '../widgets/post_ad_controls.dart';

class PostAdScreen extends StatefulWidget {
  final Map<String, dynamic>? adToEdit;
  const PostAdScreen({super.key, this.adToEdit});

  @override
  State<PostAdScreen> createState() => _PostAdScreenState();
}

class _PostAdScreenState extends State<PostAdScreen> {
  int _currentStep = 0;
  bool _isLoading = false;
  final List<GlobalKey<FormState>> _formKeys = [
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
  ];

  final SharedStorageService _storageService = SharedStorageService();
  final SharedAdService _adService = SharedAdService();
  final SharedAuthService _authService = SharedAuthService();

  // Controllers for form fields
  final _rateController = TextEditingController();

  final List<String> _selectedCategories = [];
  String? _categoryError;
  final List<XFile> _images = [];
  final List<String> _existingImageUrls = [];

  @override
  void initState() {
    super.initState();
    final user = context.read<UserProvider>().userModel;
    
    if (widget.adToEdit != null) {
      _rateController.text = widget.adToEdit!['rate']?.toString() ?? '';
      
      final categories = widget.adToEdit!['categories'] as List?;
      if (categories != null) {
        _selectedCategories.addAll(categories.map((e) => e.toString()));
      }
      
      final images = widget.adToEdit!['images'] as List?;
      if (images != null) {
        _existingImageUrls.addAll(images.map((e) => e.toString()));
      }
    } else if (user != null && user.role == 'escort') {
      final rates = user.professionalProfile?['rates'];
      _rateController.text = rates?['1 Hour (In-call)']?.toString() ?? '';
      
      if (user.escortPhotoUrl != null) {
        _existingImageUrls.add(user.escortPhotoUrl!);
      }
      final gallery = user.professionalProfile?['gallery'] as List?;
      if (gallery != null) {
        for (var url in gallery) {
          if (!_existingImageUrls.contains(url)) _existingImageUrls.add(url.toString());
        }
      }
    }
  }

  @override
  void dispose() {
    _rateController.dispose();
    super.dispose();
  }

  Future<void> _onStepContinue() async {
    if (_currentStep == 0) {
      if (_selectedCategories.isEmpty) {
        setState(() => _categoryError = 'Please select at least one category');
        return;
      } else {
        setState(() => _categoryError = null);
      }
    }

    if (_currentStep == 1) {
      if (_images.isEmpty && _existingImageUrls.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please upload at least one photo')),
        );
        return;
      }
      await _submitAd();
      return;
    }

    if (_formKeys[_currentStep].currentState?.validate() ?? true) {
      setState(() => _currentStep += 1);
    }
  }

  Future<void> _submitAd() async {
    setState(() => _isLoading = true);
    try {
      final userProvider = context.read<UserProvider>();
      final user = userProvider.userModel;
      
      if (user == null || user.role != 'escort' || user.professionalProfile == null) {
        throw Exception("You must set up your Professional Profile in Account Settings before posting an ad.");
      }

      final details = user.professionalProfile!['details'] as Map<String, dynamic>? ?? {};
      final stageName = details['Name']?.toString();
      final city = details['City']?.toString() ?? user.city;
      
      if (stageName == null || stageName.isEmpty) {
        throw Exception("Please set your Professional Name in your Professional Profile before posting an ad.");
      }

      // 1. Upload Images
      final newImageUrls = await _storageService.uploadImages(_images, 'postings/${user.uid}');
      final imageUrls = [..._existingImageUrls, ...newImageUrls];

      // 2. Save Ad to Firestore - Use details from escort profile for privacy and consistency
      final adData = {
        'userId': user.uid,
        'name': stageName, // From Professional Profile
        'age': user.age,   // From Account
        'city': city,      // From Professional Profile or Account
        'rate': double.parse(_rateController.text), // Editable for specific ad
        'description': details['Bio'] ?? user.bio,  // From Professional Profile
        'categories': _selectedCategories,          // Editable for specific ad
        'images': imageUrls,                        // Editable for specific ad
        'status': 'approved',
        'latitude': user.latitude,
        'longitude': user.longitude,
        'professionalProfile': user.professionalProfile, // Keep a snapshot
      };

      if (widget.adToEdit != null) {
        await _adService.updateAd(widget.adToEdit!['id'], adData);
      } else {
        await _adService.createAd(adData);
      }

      // Send confirmation notification
      await SharedNotificationService().sendNotification(
        NotificationModel(
          id: '', // Firestore will generate
          userId: user.uid,
          title: widget.adToEdit != null ? 'Ad Updated Successfully' : 'Ad Posted Successfully',
          body: widget.adToEdit != null 
              ? 'Your ad changes are now live!' 
              : 'Your profile is now live in $city and appearing in discovery!',
          timestamp: DateTime.now(),
          type: NotificationType.system,
        ),
      );

      // Update user profile with escort details
      if (mounted) {
        final userProvider = context.read<UserProvider>();
        final existingProfile = userProvider.userModel?.professionalProfile ?? {};
        
        // Smart merge professional profile so we don't lose data like availability or gallery
        final updatedProfessionalProfile = Map<String, dynamic>.from(existingProfile);
        
        // Update details
        updatedProfessionalProfile['details'] = {
          ...(existingProfile['details'] as Map<String, dynamic>? ?? {}),
          'Name': stageName,
          'Age': user.age?.toString(),
          'City': city,
          'Location': city,
          'Nationality': (existingProfile['details'] as Map<String, dynamic>? ?? {})['Nationality'] ?? userProvider.userModel?.country ?? 'British',
        };

        // Update rates
        updatedProfessionalProfile['rates'] = {
          ...(existingProfile['rates'] as Map<String, dynamic>? ?? {}),
          '1 Hour (In-call)': _rateController.text,
          'currency': 'USD',
        };

        // Update services - merge new selections
        final currentServices = Map<String, dynamic>.from(existingProfile['services'] ?? {});
        for (var cat in _selectedCategories) {
          currentServices[cat] = true;
        }
        updatedProfessionalProfile['services'] = currentServices;

        // Update gallery - add new images if they don't exist
        final currentGallery = List<String>.from(existingProfile['gallery'] ?? []);
        for (var url in imageUrls) {
          if (!currentGallery.contains(url)) {
            currentGallery.add(url);
          }
        }
        updatedProfessionalProfile['gallery'] = currentGallery;

        await userProvider.updateProfile(
          role: 'escort',
          // We don't overwrite firstName or photoUrl here to keep the user's client identity private.
          // The professional identity is stored in professionalProfile and escortPhotoUrl.
          escortPhotoUrl: imageUrls.isNotEmpty ? imageUrls.first : null,
          professionalProfile: updatedProfessionalProfile,
          // If they selected Elite, mark as high end so they show up in discovery
          isHighEnd: _selectedCategories.contains('Elite'),
          isVerified: _selectedCategories.contains('Elite') ? true : null,
          latitude: userProvider.userModel?.latitude,
          longitude: userProvider.userModel?.longitude,
        );
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.adToEdit != null ? 'Ad updated!' : 'Ad submitted for review!')),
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

  void _onStepCancel() {
    if (_currentStep > 0) {
      setState(() => _currentStep -= 1);
    } else {
      Navigator.pop(context);
    }
  }

  void _onCategoryToggled(String category) {
    setState(() {
      if (_selectedCategories.contains(category)) {
        _selectedCategories.remove(category);
      } else {
        _selectedCategories.add(category);
      }
      if (_selectedCategories.isNotEmpty) {
        _categoryError = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isWide = width >= AppBreakpoints.tablet;

    return Scaffold(
      appBar: _buildAppBar(context),
      body: Stack(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isWide ? 800 : double.infinity),
              child: Stepper(
                type: StepperType.horizontal,
                currentStep: _currentStep,
                onStepTapped: (step) {
                  if (_isLoading) return;
                  // Only allow tapping if the current step is valid or we are going backwards
                  if (step < _currentStep || (_formKeys[_currentStep].currentState?.validate() ?? true)) {
                    setState(() => _currentStep = step);
                  }
                },
                onStepContinue: _onStepContinue,
                onStepCancel: _onStepCancel,
                controlsBuilder: (context, details) => PostAdControls(
                  currentStep: _currentStep,
                  onContinue: details.onStepContinue,
                  onCancel: details.onStepCancel,
                  isLoading: _isLoading,
                ),
                steps: _buildSteps(),
              ),
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.close),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        widget.adToEdit != null ? 'EDIT AD' : 'POST NEW AD',
        style: GoogleFonts.cinzel(
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  List<Step> _buildSteps() {
    return [
      Step(
        isActive: _currentStep >= 0,
        state: _currentStep > 0 ? StepState.complete : StepState.indexed,
        title: const Text('Details'),
        content: Form(
          key: _formKeys[0],
          child: DetailsStep(
            rateController: _rateController,
            selectedCategories: _selectedCategories,
            onCategoryToggled: _onCategoryToggled,
            categoryError: _categoryError,
          ),
        ),
      ),
      Step(
        isActive: _currentStep >= 1,
        state: _currentStep == 1 ? StepState.editing : StepState.indexed,
        title: const Text('Photos'),
        content: PhotosStep(
          images: _images,
          existingImageUrls: _existingImageUrls,
          onImageAdded: (image) => setState(() => _images.add(image)),
          onImageRemoved: (index) => setState(() => _images.removeAt(index)),
          onExistingImageRemoved: (index) => setState(() => _existingImageUrls.removeAt(index)),
        ),
      ),
    ];
  }
}
