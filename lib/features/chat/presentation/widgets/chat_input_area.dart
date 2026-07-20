import 'dart:async';
import 'dart:math' as math;
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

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
  final bool isSending;

  const ChatInputArea({
    super.key,
    this.onSendOffer,
    this.onSendAudio,
    this.onSendMedia,
    this.onSendMessage,
    this.isSending = false,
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
      color: AppColors.whiteColor,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom + (isLandscape ? 4 : 13),
        top: isLandscape ? 4 : 12,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!keyboardOpen) ...[
            _buildQuickReplies(),
            SizedBox(height: isLandscape ? 4 : 8),
          ],
          Container(
            padding: EdgeInsets.only(top: isLandscape ? 4 : 14),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              border: Border(top: BorderSide(color: Color(0xffE7E5E0))),
            ),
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
            padding: EdgeInsets.symmetric(vertical: 4, horizontal: 4),
            child: Icon(Icons.add, color: AppColors.secondaryColor, size: 28),
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.bgColor,
              borderRadius: BorderRadius.circular(22),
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
                  fontSize: 13.sp,
                  color: AppColors.timeTextColor,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  vertical: isLandscape ? 8 : 12,
                ),
                isDense: true,
              ),
            ),
          ),
        ),
        SizedBox(width: 9),
        GestureDetector(
          onTap: () => _showOfferBottomSheet(context),
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.stepperTextColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.stepperTextColor.withOpacity(0.4),
              ),
            ),
            child: Text(
              'Offer',
              style: AppTextStyles.title3.copyWith(
                color: AppColors.stepperTextColor,
              ),
            ),
          ),
        ),
        SizedBox(width: 9),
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
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: AppColors.stepperTextColor,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: widget.isSending
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: const CircularProgressIndicator(
                      color: AppColors.whiteColor,
                      strokeWidth: 2.5,
                    ),
                  )
                : Image.asset(
                    _isTyping ? AppImages.chatsend : AppImages.mic,
                    height: 20,
                    width: 20,
                  ),
          ),
        ),
        SizedBox(width: 9),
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
      padding: EdgeInsets.symmetric(horizontal: 14),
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
                  horizontal: 12,
                  vertical: isLandscape ? 3 : 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.whiteColor,
                  borderRadius: BorderRadius.circular(20),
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
                Icons.camera_alt_outlined,
                'Camera',
                () => _pickImage(ImageSource.camera, context),
              ),
              _buildAttachmentOption(
                Icons.photo_outlined,
                'Photos',
                () => _pickImage(ImageSource.gallery, context),
              ),
              _buildAttachmentOption(
                Icons.location_on_outlined,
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

  Future<void> _openLocation(BuildContext sheetContext) async {
    Navigator.pop(sheetContext); // Close the bottom sheet
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location services are disabled.')),
          );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted)
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Location permissions are denied.')),
            );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Location permissions are permanently denied.'),
            ),
          );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final url = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=${position.latitude},${position.longitude}',
      );

      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not launch Google Maps.')),
          );
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error getting location: $e')));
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
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 16.h),
        child: Row(
          children: [
            Icon(icon, color: AppColors.stepperTextColor, size: 24.sp),
            SizedBox(width: 24.w),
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
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        maxHeight:
            MediaQuery.of(context).size.height * (isLandscape ? 0.92 : 0.85),
      ),
      builder: (context) {
        return _OfferBottomSheet(onSendOffer: widget.onSendOffer);
      },
    );
  }
}

class _OfferBottomSheet extends StatefulWidget {
  final void Function(
    String amount,
    String original,
    String percent,
    void Function(bool success) onComplete,
  )?
  onSendOffer;

  const _OfferBottomSheet({super.key, this.onSendOffer});

  @override
  State<_OfferBottomSheet> createState() => _OfferBottomSheetState();
}

class _OfferBottomSheetState extends State<_OfferBottomSheet> {
  int _selectedOfferIndex = 0;
  bool _isLoading = false;
  final List<Map<String, dynamic>> _offers = [
    {'amount': '765', 'percentage': '90%', 'label': 'Best Chance'},
    {'amount': '723', 'percentage': '85%', 'label': 'Fair Offer'},
    {'amount': '680', 'percentage': '80%', 'label': 'Low Offer'},
  ];

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          top: 12.h,
          bottom: MediaQuery.of(context).padding.bottom + 16.h,
          left: 20.w,
          right: 20.w,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.ScrollColor,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ),
            SizedBox(height: isLandscape ? 10.h : 24.h),
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  behavior: HitTestBehavior.opaque,
                  child: Image.asset(
                    AppImages.arrowleft,
                    height: 24.h,
                    width: 24.w,
                  ),
                ),
                SizedBox(width: 4.w),
                Text(
                  'Make an Offer',
                  style: AppTextStyles.headerText.copyWith(),
                ),
              ],
            ),
            SizedBox(height: isLandscape ? 10.h : 20.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: 20.w,
                vertical: isLandscape ? 8.h : 16.h,
              ),
              decoration: BoxDecoration(
                color: AppColors.bgColor,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Row(
                children: [
                  Text('\$', style: AppTextStyles.bodyMedium15),
                  SizedBox(width: 8.w),
                  Text(
                    _offers[_selectedOfferIndex]['amount'],
                    style: AppTextStyles.descriptions2.copyWith(
                      fontSize: 22.sp,
                      color: AppColors.chatIconColor,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: isLandscape ? 8.h : 15.h),
            Row(
              children: List.generate(_offers.length, (index) {
                final isSelected = _selectedOfferIndex == index;
                final offer = _offers[index];
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedOfferIndex = index;
                      });
                    },
                    child: Container(
                      margin: EdgeInsets.only(
                        left: index == 0 ? 0 : 6.w,
                        right: index == _offers.length - 1 ? 0 : 6.w,
                      ),
                      padding: EdgeInsets.symmetric(
                        vertical: isLandscape ? 5.h : 8.h,
                        horizontal: 10.w,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.stepperTextColor.withValues(alpha: 0.1)
                            : AppColors.bgColor,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.stepperTextColor
                              : AppColors.bgColor,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '\$${offer['amount']}',
                            style: AppTextStyles.title9.copyWith(
                              color: isSelected
                                  ? AppColors.stepperTextColor
                                  : AppColors.chatIconColor,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            '${offer['percentage']} · ${offer['label']}',
                            style: AppTextStyles.bodyMedium20.copyWith(
                              color: isSelected
                                  ? AppColors.stepperTextColor
                                  : AppColors.chatIconColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
            SizedBox(height: isLandscape ? 12.h : 23.h),
            GestureDetector(
              onTap: () {
                if (_isLoading) return;
                if (widget.onSendOffer != null) {
                  setState(() {
                    _isLoading = true;
                  });
                  widget.onSendOffer!(
                    _offers[_selectedOfferIndex]['amount'],
                    '\$450',
                    _offers[_selectedOfferIndex]['percentage'],
                    (success) {
                      if (mounted) {
                        setState(() {
                          _isLoading = false;
                        });
                        Navigator.pop(context);
                        if (!success) {
                          debugPrint('Offer failed or encountered an issue.');
                        }
                      }
                    },
                  );
                } else {
                  Navigator.pop(context);
                }
              },
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  vertical: isLandscape ? 10.h : 14.h,
                ),
                decoration: BoxDecoration(
                  color: AppColors.stepperTextColor,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                alignment: Alignment.center,
                child: _isLoading
                    ? const _ThreeDotsLoading()
                    : Text(
                        'Send Offer . \$${_offers[_selectedOfferIndex]['amount']}',
                        style: AppTextStyles.buttonText.copyWith(
                          color: AppColors.whiteColor,
                          fontSize: 15.sp,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Animated 3-dot loading ───────────────────────────────────────────────────

class _ThreeDotsLoading extends StatefulWidget {
  const _ThreeDotsLoading();

  @override
  State<_ThreeDotsLoading> createState() => _ThreeDotsLoadingState();
}

class _ThreeDotsLoadingState extends State<_ThreeDotsLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (_, __) {
            final offset = (_controller.value + i / 3) % 1.0;
            final dy = math.sin(offset * 2 * math.pi) * 3;
            return Container(
              margin: EdgeInsets.symmetric(horizontal: 1.5.w),
              transform: Matrix4.translationValues(0, dy * 2, 0),
              width: 6.w,
              height: 6.w,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            );
          },
        );
      }),
    );
  }
}
