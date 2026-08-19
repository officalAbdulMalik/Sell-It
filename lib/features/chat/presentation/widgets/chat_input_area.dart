import 'dart:async';
import 'dart:math' as math;
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cell_it/features/chat/presentation/widgets/offer_bottom_sheet.dart';
import 'package:cell_it/features/chat/presentation/widgets/location_picker_bottom_sheet.dart';

class ChatInputArea extends StatefulWidget {
  final void Function(
    String amount,
    String original,
    String percent,
    void Function(bool success) onComplete,
  )?
  onSendOffer;
  final Function(String duration, String path)? onSendAudio;
  final Function(String filePath, String messageType)? onSendMedia;
  final Function(String)? onSendMessage;
  final void Function(double lat, double lng)? onSendLocation;
  final VoidCallback? onLocationFetchStart;
  final VoidCallback? onLocationFetchEnd;
  final bool isSending;
  final bool isChatEmpty;
  final bool showOfferButton;
  final int adPrice;

  const ChatInputArea({
    super.key,
    this.onSendOffer,
    this.onSendAudio,
    this.onSendMedia,
    this.onSendMessage,
    this.onSendLocation,
    this.onLocationFetchStart,
    this.onLocationFetchEnd,
    this.isSending = false,
    this.isChatEmpty = false,
    this.showOfferButton = false,
    this.adPrice = 0,
  });

  @override
  State<ChatInputArea> createState() => _ChatInputAreaState();
}

class _ChatInputAreaState extends State<ChatInputArea> {
  final TextEditingController _controller = TextEditingController();
  final _audioRecorder = AudioRecorder();
  bool _isTyping = false;
  bool _isRecording = false;
  Timer? _recordTimer;
  Timer? _waveTimer;
  int _recordingDuration = 0;
  List<int> _currentHeights = [];
  final List<int> _baseHeights = [
    4,
    6,
    8,
    5,
    12,
    16,
    12,
    8,
    20,
    24,
    18,
    10,
    6,
    8,
    14,
    18,
    12,
    16,
    20,
    22,
    14,
    10,
    6,
    4,
  ];
  final _random = math.Random();

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final directory = await getApplicationDocumentsDirectory();
        final path =
            '${directory.path}/voice_note_${DateTime.now().millisecondsSinceEpoch}.m4a';
        await _audioRecorder.start(const RecordConfig(), path: path);
        setState(() {
          _isRecording = true;
          _recordingDuration = 0;
        });
        _recordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          setState(() {
            _recordingDuration++;
          });
        });
        _waveTimer = Timer.periodic(const Duration(milliseconds: 150), (timer) {
          setState(() {
            _currentHeights = _baseHeights.map((h) {
              final variation = _random.nextInt(10) - 5;
              final newH = h + variation;
              return newH > 3 ? newH : 3;
            }).toList();
          });
        });
      }
    } catch (e) {
      debugPrint('Error starting record: $e');
    }
  }

  Future<String?> _stopRecording() async {
    try {
      _recordTimer?.cancel();
      _waveTimer?.cancel();
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _currentHeights = List.from(_baseHeights);
      });
      if (path != null) {
        debugPrint('Voice note saved at: $path');
      }
      return path;
    } catch (e) {
      debugPrint('Error stopping record: $e');
      _recordTimer?.cancel();
      _waveTimer?.cancel();
      setState(() {
        _isRecording = false;
        _currentHeights = List.from(_baseHeights);
      });
      return null;
    }
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _currentHeights = List.from(_baseHeights);
    _controller.addListener(() {
      setState(() {
        _isTyping = _controller.text.trim().isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _recordTimer?.cancel();
    _waveTimer?.cancel();
    _audioRecorder.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    return Container(
      padding: EdgeInsets.only(
        bottom: keyboardOpen
            ? MediaQuery.of(context).viewInsets.bottom
            : MediaQuery.of(context).padding.bottom + (isLandscape ? 4 : 13),
        top: isLandscape ? 4 : 12,
      ),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        border: Responsive.isTablet(context)
            ? null
            : Border(top: BorderSide(color: Color(0xffE7E5E0))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!keyboardOpen && widget.isChatEmpty) ...[
            _buildQuickReplies(),
            SizedBox(height: isLandscape ? 4 : 8),
          ],
          Container(
            padding: EdgeInsets.only(top: isLandscape ? 4 : 14),
            decoration: BoxDecoration(color: AppColors.whiteColor),
            child: _isRecording ? _buildRecordingUI() : _buildNormalInputUI(),
          ),
        ],
      ),
    );
  }

  Widget _buildDummyWaveform({required Color color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: _currentHeights
          .map(
            (h) => Container(
              width: 3.w,
              height: h.h,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildRecordingUI() {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final btnPadding = isLandscape ? 6.w : 8.w;
    final iconSize = isLandscape ? 14.sp : 18.sp;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 16.w,
        vertical: isLandscape ? 4.h : 8.h,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              _stopRecording(); // discard
            },
            child: Container(
              padding: EdgeInsets.all(btnPadding),
              decoration: const BoxDecoration(
                color: AppColors.redColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.delete_outline,
                color: AppColors.whiteColor,
                size: iconSize,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            _formatDuration(_recordingDuration),
            style: AppTextStyles.bodyMedium17.copyWith(
              fontSize: isLandscape ? 12.sp : 15.sp,
              color: AppColors.titleTextColor,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: _buildDummyWaveform(color: AppColors.stepperTextColor),
          ),
          SizedBox(width: 12.w),
          GestureDetector(
            onTap: () async {
              final durationString = _formatDuration(_recordingDuration);
              final path = await _stopRecording();
              if (widget.onSendMedia != null && path != null) {
                widget.onSendMedia!(path, 'audio');
              } else if (widget.onSendAudio != null && path != null) {
                widget.onSendAudio!(durationString, path);
              }
            },
            child: Container(
              padding: EdgeInsets.all(btnPadding),
              decoration: BoxDecoration(
                color: AppColors.stepperTextColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.send,
                color: AppColors.whiteColor,
                size: iconSize,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNormalInputUI() {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return Row(
      children: [
        GestureDetector(
          onTap: () => _showAttachmentBottomSheet(context),
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 15.w),
            child: Icon(
              Icons.add,
              color: AppColors.dotsColor,
              size: Responsive.isTablet(context) ? 25.sp : 20.sp,
            ),
          ),
        ),
        SizedBox(width: 9.w),
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            decoration: BoxDecoration(
              color: AppColors.bgColor,
              borderRadius: BorderRadius.circular(22.r),
            ),
            child: TextField(
              controller: _controller,
              style: AppTextStyles.bodyMedium19.copyWith(
                fontSize: 13.sp,
                color: AppColors.titleTextColor,
              ),
              decoration: InputDecoration(
                hintText: 'Type a message...',
                hintStyle: AppTextStyles.bodyMedium19.copyWith(
                  fontSize: Responsive.isTablet(context) ? 14.sp : 13.sp,
                  color: AppColors.timeTextColor,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  vertical: isLandscape ? 8 : 14.h,
                ),
                isDense: true,
              ),
            ),
          ),
        ),
        SizedBox(width: 9.w),
        if (widget.showOfferButton) ...[
          GestureDetector(
            onTap: () => _showOfferBottomSheet(context),
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: Responsive.isTablet(context) ? 36.h : 30.h,
              alignment: Alignment.center,
              padding: EdgeInsets.symmetric(
                horizontal: Responsive.isTablet(context) ? 12.59.w : 7.w,
              ),
              decoration: BoxDecoration(
                color: AppColors.stepperTextColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(
                  width: 1.5,
                  color: AppColors.stepperTextColor.withValues(alpha: 0.19),
                ),
              ),
              child: Text(
                'Offer',
                style: AppTextStyles.title3.copyWith(
                  color: AppColors.stepperTextColor,
                  fontSize: Responsive.isTablet(context) ? 13.sp : 12.sp,
                ),
              ),
            ),
          ),
          SizedBox(width: 9.w),
        ],
        GestureDetector(
          onTap: () {
            if (widget.isSending) return;
            if (_isTyping) {
              if (widget.onSendMessage != null &&
                  _controller.text.trim().isNotEmpty) {
                widget.onSendMessage!(_controller.text.trim());
              }
              _controller.clear();
              setState(() => _isTyping = false);
            } else {
              _startRecording();
            }
          },
          child: Container(
            height: Responsive.isTablet(context) ? 35.h : 30.h,
            width: Responsive.isTablet(context) ? 35.w : 30.w,
            decoration: BoxDecoration(
              color: AppColors.stepperTextColor,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: widget.isSending
                ? SizedBox(
                    height: 20.h,
                    width: 20.w,
                    child: const CircularProgressIndicator(
                      color: AppColors.whiteColor,
                      strokeWidth: 2.5,
                    ),
                  )
                : Image.asset(
                    _isTyping ? AppImages.chatsend : AppImages.mic,
                    height: Responsive.isTablet(context) ? 23.h : 18.h,
                    width: Responsive.isTablet(context) ? 18.w : 14.w,
                  ),
          ),
        ),
        SizedBox(width: 9.w),
      ],
    );
  }

  Widget _buildQuickReplies() {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final replies = [
      'Is this still available? 👋',
      'Can you lower the price?',
      'I can pick it up today',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: replies.asMap().entries.map((entry) {
          final index = entry.key;
          final reply = entry.value;
          return Padding(
            padding: EdgeInsets.only(right: index < replies.length - 1 ? 8 : 0),
            child: GestureDetector(
              onTap: () {
                _controller.text = reply;
                _controller.selection = TextSelection.fromPosition(
                  TextPosition(offset: _controller.text.length),
                );
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 13.w,
                  vertical: isLandscape ? 3 : 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.whiteColor,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: Color(0xffE7E5E0)),
                ),
                child: Text(
                  reply,
                  style: AppTextStyles.bodyMedium19.copyWith(
                    fontSize: isLandscape ? 10.sp : 12.sp,
                    color: AppColors.dotsColor,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showAttachmentBottomSheet(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    if (isTablet) {
      showDialog(
        context: context,
        builder: (context) {
          return Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: EdgeInsets.zero,
            alignment: Alignment.bottomLeft,
            child: Container(
              width: 200.w,
              margin: EdgeInsets.only(left: 364.w, bottom: 80.h),
              padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.w),
              decoration: BoxDecoration(
                color: AppColors.whiteColor,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => _pickImage(ImageSource.gallery, context),
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8.w),
                          decoration: BoxDecoration(
                            color: AppColors.stepperTextColor.withValues(
                              alpha: 0.1,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Image.asset(
                            AppImages.gallery,
                            height: 16.h,
                            width: 16.w,
                            color: AppColors.stepperTextColor,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Text(
                          'Upload',
                          style: AppTextStyles.bodyMedium19.copyWith(
                            color: AppColors.blackTextColor,
                            fontSize: 14.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),
                  GestureDetector(
                    onTap: () => _openLocation(context),
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8.w),
                          decoration: BoxDecoration(
                            color: AppColors.stepperTextColor.withValues(
                              alpha: 0.1,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Image.asset(
                            AppImages.locationIcon,
                            height: 16.h,
                            width: 16.w,
                            color: AppColors.stepperTextColor,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Text(
                          'Location',
                          style: AppTextStyles.bodyMedium19.copyWith(
                            color: AppColors.blackTextColor,
                            fontSize: 14.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } else {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (context) {
          return Container(
            padding: EdgeInsets.only(
              top: 12.h,
              bottom: MediaQuery.of(context).padding.bottom + 16.h,
            ),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Grabber
                Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColors.ScrollColor,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(height: 24.h),
                _buildAttachmentOption(
                  AppImages.camera,
                  'Camera',
                  () => _pickImage(ImageSource.camera, context),
                ),
                _buildAttachmentOption(
                  AppImages.gallery,
                  'Photos',
                  () => _pickImage(ImageSource.gallery, context),
                ),
                _buildAttachmentOption(
                  AppImages.locationIcon,
                  'Location',
                  () => _openLocation(context),
                ),
                SizedBox(height: 16.h),
              ],
            ),
          );
        },
      );
    }
  }

  Future<void> _openLocation(BuildContext sheetContext) async {
    Navigator.pop(sheetContext); // Close the bottom sheet

    if (widget.onSendLocation == null) return;

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        widget.onLocationFetchEnd?.call();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location services are disabled.')),
          );
        }
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          widget.onLocationFetchEnd?.call();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Location permissions are denied.')),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        widget.onLocationFetchEnd?.call();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Location permissions are permanently denied.'),
            ),
          );
        }
        return;
      }

      widget.onLocationFetchStart?.call();

      Position? position = await Geolocator.getLastKnownPosition();
      if (position == null) {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 3),
        );
      }

      widget.onLocationFetchEnd?.call();
      widget.onSendLocation!(position.latitude, position.longitude);
    } catch (e) {
      widget.onLocationFetchEnd?.call();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error getting location: $e')));
      }
    }
  }

  Future<void> _pickImage(ImageSource source, BuildContext context) async {
    Navigator.pop(context); // Close the bottom sheet
    final picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(source: source);
      if (image != null) {
        debugPrint('Image picked: ${image.path}');
        if (widget.onSendMedia != null) {
          widget.onSendMedia!(image.path, 'image');
        }
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  Widget _buildAttachmentOption(
    String ImagePath,
    String title,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 42.w, vertical: 16.h),
        child: Row(
          children: [
            Image.asset(ImagePath, height: 17.h, width: 17.w),
            SizedBox(width: 11.w),
            Text(
              title,
              style: AppTextStyles.bodyMedium19.copyWith(
                color: AppColors.blackTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showOfferBottomSheet(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final isTablet = Responsive.isTablet(context);

    if (isTablet) {
      showDialog(
        context: context,
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: EdgeInsets.zero,
          alignment: Alignment.bottomCenter,
          child: OfferBottomSheet(
            onSendOffer: widget.onSendOffer,
            adPrice: widget.adPrice,
          ),
        ),
      );
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        constraints: BoxConstraints(
          maxHeight:
              MediaQuery.of(context).size.height * (isLandscape ? 0.92 : 0.85),
        ),
        builder: (context) {
          return OfferBottomSheet(
            onSendOffer: widget.onSendOffer,
            adPrice: widget.adPrice,
          );
        },
      );
    }
  }
}
