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
import 'package:cell_it/features/chat/presentation/widgets/offer_bottom_sheet.dart';
import 'package:cell_it/features/chat/presentation/widgets/location_picker_bottom_sheet.dart';
import 'package:cell_it/core/utils/responsive.dart';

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
        border: Border(top: BorderSide(color: Color(0xffE7E5E0))),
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
              width: 3.sp,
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
    final btnPadding = isLandscape ? 6.sp : 8.sp;
    final iconSize = isLandscape ? 14.sp : 18.sp;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 16.sp,
        vertical: isLandscape ? 4.sp : 8.sp,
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
          SizedBox(width: 12.sp),
          Text(
            _formatDuration(_recordingDuration),
            style: AppTextStyles.bodyMedium17.copyWith(
              fontSize: isLandscape ? 12.sp : 15.sp,
              color: AppColors.titleTextColor,
            ),
          ),
          SizedBox(width: 12.sp),
          Expanded(
            child: _buildDummyWaveform(color: AppColors.stepperTextColor),
          ),
          SizedBox(width: 12.sp),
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
    final isTablet = Responsive.isTablet(context);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    final double plusIconSize = isTablet ? 20.sp : 20.sp;
    final double textFieldFontSize = isTablet ? 14.sp : 13.sp;
    final double offerFontSize = isTablet ? 13.sp : 12.sp;
    final double buttonHeight = isTablet ? 36.sp : 30.sp;
    final double sendBtnSize = isTablet ? 36.sp : 30.sp;
    final double micImgHeight = isTablet ? 18.sp : 18.sp;
    final double micImgWidth = isTablet ? 14.sp : 14.sp;

    return Row(
      children: [
        GestureDetector(
          onTap: () => _showAttachmentBottomSheet(context),
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: 4.sp,
              horizontal: isTablet ? 12.sp : 15.sp,
            ),
            child: Icon(
              Icons.add,
              color: AppColors.dotsColor,
              size: plusIconSize,
            ),
          ),
        ),
        SizedBox(width: isTablet ? 8.sp : 9.sp),
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: isTablet ? 12.sp : 14.sp),
            decoration: BoxDecoration(
              color: AppColors.bgColor,
              borderRadius: BorderRadius.circular(22.r),
            ),
            child: TextField(
              controller: _controller,
              style: AppTextStyles.bodyMedium19.copyWith(
                fontSize: textFieldFontSize,
                color: AppColors.titleTextColor,
              ),
              decoration: InputDecoration(
                hintText: 'Type a message...',
                hintStyle: AppTextStyles.bodyMedium19.copyWith(
                  fontSize: textFieldFontSize,
                  color: AppColors.timeTextColor,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  vertical: isTablet ? 10.sp : (isLandscape ? 8 : 14.sp),
                ),
                isDense: true,
              ),
            ),
          ),
        ),
        SizedBox(width: isTablet ? 8.sp : 9.sp),
        if (widget.showOfferButton) ...[
          GestureDetector(
            onTap: () => _showOfferBottomSheet(context),
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: buttonHeight,
              alignment: Alignment.center,
              padding: EdgeInsets.symmetric(
                horizontal: isTablet ? 12.sp : 7.sp,
              ),
              decoration: BoxDecoration(
                color: AppColors.stepperTextColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(
                  width: isTablet ? 1.5 : 1.5,
                  color: AppColors.stepperTextColor.withValues(alpha: 0.19),
                ),
              ),
              child: Text(
                'Offer',
                style: AppTextStyles.title3.copyWith(
                  color: AppColors.stepperTextColor,
                  fontSize: offerFontSize,
                ),
              ),
            ),
          ),
          SizedBox(width: isTablet ? 8.sp : 9.sp),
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
            height: sendBtnSize,
            width: sendBtnSize,
            decoration: BoxDecoration(
              color: AppColors.stepperTextColor,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: widget.isSending
                ? SizedBox(
                    height: isTablet ? 18.sp : 20.sp,
                    width: isTablet ? 18.sp : 20.sp,
                    child: const CircularProgressIndicator(
                      color: AppColors.whiteColor,
                      strokeWidth: 2.0,
                    ),
                  )
                : Image.asset(
                    _isTyping ? AppImages.chatsend : AppImages.mic,
                    height: micImgHeight,
                    width: micImgWidth,
                  ),
          ),
        ),
        SizedBox(width: isTablet ? 8.sp : 9.sp),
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
      padding: EdgeInsets.symmetric(horizontal: 16.sp),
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
                  horizontal: 13.sp,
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
    showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (context) {
          return Container(
            padding: EdgeInsets.only(
              top: 12.sp,
              bottom: MediaQuery.of(context).padding.bottom + 16.sp,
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
                  width: 40.sp,
                  height: 4.sp,
                  decoration: BoxDecoration(
                    color: AppColors.ScrollColor,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(height: 24.sp),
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
                SizedBox(height: 16.sp),
              ],
            ),
          );
        },
      );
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
        padding: EdgeInsets.symmetric(horizontal: 42.sp, vertical: 16.sp),
        child: Row(
          children: [
            Image.asset(ImagePath, height: 17.sp, width: 17.sp),
            SizedBox(width: 11.sp),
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
          return OfferBottomSheet(
            onSendOffer: widget.onSendOffer,
            adPrice: widget.adPrice,
          );
        },
      );
  }
}
