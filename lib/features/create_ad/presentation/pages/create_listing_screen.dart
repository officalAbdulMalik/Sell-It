import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cell_it/core/di/injection_container.dart';
import 'package:cell_it/core/services/location_service.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/create_ad_barrel.dart';

class CreateListingScreen extends StatefulWidget {
  final int currentStep;
  final int totalSteps;

  const CreateListingScreen({
    super.key,
    this.currentStep = 1,
    this.totalSteps = 4,
  });

  @override
  State<CreateListingScreen> createState() => _CreateListingScreenState();
}

class _CreateListingScreenState extends State<CreateListingScreen> {
  final ImagePicker _picker = ImagePicker();
  final List<String> _selectedImagePaths = [];

  late final PrepareMediaBloc _prepareMediaBloc;
  late final ListingUploadBloc _listingUploadBloc;

  String? _videoPath;

  @override
  void initState() {
    super.initState();
    _prepareMediaBloc = sl<PrepareMediaBloc>();
    _listingUploadBloc = sl<ListingUploadBloc>();
  }

  @override
  void dispose() {
    _prepareMediaBloc.close();
    _listingUploadBloc.close();
    super.dispose();
  }

  /// Kicks off the local media pipeline for a picked/recorded video.
  void _processVideo(String videoPath) {
    setState(() {
      _videoPath = videoPath;
    });
    _listingUploadBloc.add(const ListingUploadReset());
    _prepareMediaBloc.add(PrepareMediaStarted(sourcePath: videoPath));
  }

  /// Continues to AI analysis once media upload finishes.
  Future<void> _continueToAnalysis(ListingUploadSuccess uploadState) async {
    final videoPath = _videoPath;
    if (videoPath == null) return;

    final sign = uploadState.signResponse;
    final locationDetails = await LocationService.getCurrentLocationDetails(
      promptPermission: false,
    );
    final location =
        locationDetails == null
            ? null
            : {
              'coordinates': [locationDetails['lng'], locationDetails['lat']],
              'city': locationDetails['city'],
              'address': locationDetails['address'],
            };

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (context) => AnalyzingVideoScreen(
              adId: sign.adId,
              frameKeys: sign.frameKeys,
              thumbnailKey: sign.thumbnailKey,
              audioKey: sign.audioKey,
              videoKey: sign.videoKey,
              localVideoPath: videoPath,
              imagePaths: List.unmodifiable(_selectedImagePaths),
              location: location,
              deviceHints: const {'currency': 'PKR'},
            ),
      ),
    );
  }

  Future<void> _recordVideo() async {
    try {
      final XFile? video = await _picker.pickVideo(
        source: ImageSource.camera,
        maxDuration: const Duration(seconds: 60),
      );
      if (video != null) {
        _processVideo(video.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Camera unavailable or permission denied: ${e.toString()}',
            ),
          ),
        );
      }
    }
  }

  Future<void> _pickFromLibrary() async {
    try {
      final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
      if (video != null) {
        _processVideo(video.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Gallery permissions denied. Please enable them in settings.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> picked = await _picker.pickMultiImage(imageQuality: 85);
      if (picked.isEmpty) return;
      setState(() {
        for (final img in picked) {
          if (!_selectedImagePaths.contains(img.path)) {
            _selectedImagePaths.add(img.path);
          }
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Gallery permissions denied. Please enable them in settings.',
            ),
          ),
        );
      }
    }
  }

  void _removeImage(int index) {
    setState(() => _selectedImagePaths.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<PrepareMediaBloc, PrepareMediaState>(
          bloc: _prepareMediaBloc,
          listener: (context, state) {
            if (state is PrepareMediaReady) {
              _listingUploadBloc.add(
                ListingUploadRequested(media: state.result),
              );
            } else if (state is PrepareMediaFailure) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
        ),
        BlocListener<ListingUploadBloc, ListingUploadState>(
          bloc: _listingUploadBloc,
          listener: (context, state) {
            if (state is ListingUploadFailure) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
        ),
      ],
      child: BlocBuilder<PrepareMediaBloc, PrepareMediaState>(
        bloc: _prepareMediaBloc,
        builder: (context, prepareState) {
          return BlocBuilder<ListingUploadBloc, ListingUploadState>(
            bloc: _listingUploadBloc,
            builder: (context, uploadState) {
              void handleContinue() {
                if (uploadState is ListingUploadSuccess) {
                  _continueToAnalysis(uploadState);
                }
              }

              void handleRetry() {
                _listingUploadBloc.add(const ListingUploadRetry());
              }

              if (Responsive.isTablet(context)) {
                return TabletCreateListingView(
                  currentStep: widget.currentStep,
                  totalSteps: widget.totalSteps,
                  videoPath: _videoPath,
                  prepareMediaState: prepareState,
                  uploadState: uploadState,
                  onPickFromLibrary: _pickFromLibrary,
                  onRecordVideo: _recordVideo,
                  onContinue: handleContinue,
                  onRetryUpload: handleRetry,
                );
              }

              return MobileCreateListingView(
                currentStep: widget.currentStep,
                totalSteps: widget.totalSteps,
                videoPath: _videoPath,
                selectedImagePaths: _selectedImagePaths,
                prepareMediaState: prepareState,
                uploadState: uploadState,
                onRecordVideo: _recordVideo,
                onPickImages: _pickImages,
                onRemoveImage: _removeImage,
                onContinue: handleContinue,
                onRetryUpload: handleRetry,
              );
            },
          );
        },
      ),
    );
  }
}
