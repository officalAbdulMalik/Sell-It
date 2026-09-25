import 'package:flutter/material.dart';
import 'package:cell_it/configs/color/colors.dart';

class ChatSkeleton extends StatelessWidget {
  const ChatSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ChatShimmer(width: 70, height: 70, radius: 12),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: ChatShimmer(
                            width: double.infinity,
                            height: 16,
                          ),
                        ),
                        SizedBox(width: 10),
                        ChatShimmer(width: 40, height: 12),
                      ],
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        ChatShimmer(width: 60, height: 14),
                        SizedBox(width: 10),
                        ChatShimmer(width: 50, height: 14, radius: 12),
                      ],
                    ),
                    SizedBox(height: 14),
                    Row(
                      children: [
                        ChatShimmer(width: 20, height: 20, radius: 10),
                        SizedBox(width: 6),
                        ChatShimmer(width: 80, height: 12),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ChatShimmer extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const ChatShimmer({
    super.key,
    this.width,
    required this.height,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.borderOutlineColor,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
