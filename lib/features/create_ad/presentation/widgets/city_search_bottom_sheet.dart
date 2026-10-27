import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/constants/api_url.dart';

import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class CitySearchBottomSheet extends StatefulWidget {
  const CitySearchBottomSheet({super.key});

  @override
  State<CitySearchBottomSheet> createState() => _CitySearchBottomSheetState();
}

class _CitySearchBottomSheetState extends State<CitySearchBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  List<dynamic> _results = [];
  bool _isLoading = false;

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    final trimmedQuery = query.trim();

    if (trimmedQuery.isEmpty) {
      setState(() {
        _results = [];
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    _debounce = Timer(const Duration(milliseconds: 500), () {
      _searchPlaces(trimmedQuery);
    });
  }

  Future<void> _searchPlaces(String query) async {
    try {
      final token = TokenManager.instance.getToken();
      final url = ApiUrl.searchPlaces(query);
      final headers = <String, String>{
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      final response = await http.get(Uri.parse(url), headers: headers);
      if (response.statusCode == 200) {
        final jsonMap = jsonDecode(response.body);
        if (jsonMap['success'] == true && jsonMap['data'] != null) {
          if (mounted) {
            setState(() {
              _results = jsonMap['data'];
            });
          }
        } else {
          if (mounted) {
            setState(() {
              _results = [];
            });
          }
        }
      }
    } catch (e) {
      print('Error searching places: $e');
      if (mounted) {
        setState(() {
          _results = [];
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          SizedBox(height: 12.sp),
          Container(
            width: 40.sp,
            height: 4.sp,
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          SizedBox(height: 20.sp),
          Text(
            context.l10n.selectCity,
            style: AppTextStyles.headerText.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 20.sp),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.sp),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: context.l10n.searchCityHint,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.borderOutlineColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.borderOutlineColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.primaryColor),
                ),
                contentPadding: EdgeInsets.symmetric(vertical: 12.sp),
              ),
            ),
          ),
          SizedBox(height: 10.sp),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _results.isEmpty && _searchController.text.isNotEmpty
                ? Center(child: Text(context.l10n.regionNotSupported))
                : ListView.builder(
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final item = _results[index];
                      final city = item['city'] ?? '';
                      final admin = item['admin_name'] ?? '';
                      final address = (city.isNotEmpty && admin.isNotEmpty)
                          ? '$city, $admin'
                          : city;

                      return ListTile(
                        leading: const Icon(Icons.location_on_outlined),
                        title: Text(city, style: AppTextStyles.labelText),
                        subtitle: Text(
                          admin,
                          style: AppTextStyles.bodyMedium19.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                        onTap: () {
                          Navigator.pop(context, {
                            'city': city,
                            'address': address,
                            'lat': item['lat'] != null
                                ? (item['lat'] as num).toDouble()
                                : 0.0,
                            'lng': item['lng'] != null
                                ? (item['lng'] as num).toDouble()
                                : 0.0,
                          });
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
