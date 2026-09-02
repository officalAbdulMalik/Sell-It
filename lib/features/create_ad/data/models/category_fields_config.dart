class CategoryFieldOption {
  final String name;
  final List<String> predefinedValues;
  final bool allowCustomValue;
  final String hintText;

  const CategoryFieldOption({
    required this.name,
    this.predefinedValues = const [],
    this.allowCustomValue = true,
    this.hintText = '',
  });
}

class CategoryFieldsConfig {
  static const List<CategoryFieldOption> _mobileFields = [
    CategoryFieldOption(
      name: 'Storage',
      predefinedValues: ['64 GB', '128 GB', '256 GB', '512 GB', '1 TB'],
      allowCustomValue: true,
      hintText: 'e.g. 256 GB',
    ),
    CategoryFieldOption(
      name: 'RAM',
      predefinedValues: ['4 GB', '6 GB', '8 GB', '12 GB', '16 GB'],
      allowCustomValue: true,
      hintText: 'e.g. 8 GB',
    ),
    CategoryFieldOption(
      name: 'Color',
      predefinedValues: [
        'Black',
        'White',
        'Silver',
        'Gray',
        'Space Gray',
        'Gold',
        'Blue',
        'Green',
        'Purple',
        'Red',
      ],
      allowCustomValue: true,
      hintText: 'e.g. Midnight Black',
    ),
    CategoryFieldOption(
      name: 'Battery Health',
      predefinedValues: ['100%', '95%+', '90%+', '85%+', '80%+', 'Below 80%'],
      allowCustomValue: true,
      hintText: 'e.g. 92%',
    ),
    CategoryFieldOption(
      name: 'SIM Type',
      predefinedValues: ['Physical SIM', 'Dual SIM', 'eSIM + Physical SIM', 'Dual eSIM'],
      allowCustomValue: false,
    ),
    CategoryFieldOption(
      name: 'Warranty',
      predefinedValues: [
        'Under Brand Warranty',
        'Shop Warranty',
        'Expired',
        'No Warranty',
      ],
      allowCustomValue: false,
    ),
    CategoryFieldOption(
      name: 'PTA Status',
      predefinedValues: ['Approved', 'Non-PTA', 'CPID Approved', 'Vip'],
      allowCustomValue: false,
    ),
    CategoryFieldOption(
      name: 'Accessories Included',
      predefinedValues: ['Box & Charger', 'Box Only', 'Charger Only', 'Phone Only'],
      allowCustomValue: true,
      hintText: 'e.g. Box & Original Cable',
    ),
  ];

  static const List<CategoryFieldOption> _vehicleFields = [
    CategoryFieldOption(
      name: 'Year',
      predefinedValues: [
        '2026', '2025', '2024', '2023', '2022', '2021', '2020',
        '2019', '2018', '2017', '2016', '2015', '2014', '2013',
        '2012', '2011', '2010', 'Older',
      ],
      allowCustomValue: true,
      hintText: 'e.g. 2022',
    ),
    CategoryFieldOption(
      name: 'Fuel Type',
      predefinedValues: ['Petrol', 'Diesel', 'Hybrid', 'Electric', 'CNG', 'LPG'],
      allowCustomValue: false,
    ),
    CategoryFieldOption(
      name: 'Transmission',
      predefinedValues: ['Automatic', 'Manual', 'CVT'],
      allowCustomValue: false,
    ),
    CategoryFieldOption(
      name: 'Mileage / KM',
      predefinedValues: [
        '0 - 10,000 km',
        '10,000 - 30,000 km',
        '30,000 - 60,000 km',
        '60,000 - 100,000 km',
        '100,000+ km',
      ],
      allowCustomValue: true,
      hintText: 'e.g. 45,000 km',
    ),
    CategoryFieldOption(
      name: 'Color',
      predefinedValues: ['White', 'Black', 'Silver', 'Grey', 'Blue', 'Red', 'Brown'],
      allowCustomValue: true,
      hintText: 'e.g. Pearl White',
    ),
    CategoryFieldOption(
      name: 'Registration City',
      predefinedValues: ['Lahore', 'Karachi', 'Islamabad', 'Rawalpindi', 'Un-registered'],
      allowCustomValue: true,
      hintText: 'e.g. Lahore',
    ),
    CategoryFieldOption(
      name: 'Assembly',
      predefinedValues: ['Local', 'Imported'],
      allowCustomValue: false,
    ),
    CategoryFieldOption(
      name: 'Engine Capacity (cc)',
      predefinedValues: ['660 cc', '1000 cc', '1300 cc', '1500 cc', '1800 cc', '2000 cc+'],
      allowCustomValue: true,
      hintText: 'e.g. 1500 cc',
    ),
  ];

  static const List<CategoryFieldOption> _computerFields = [
    CategoryFieldOption(
      name: 'Processor',
      predefinedValues: [
        'Apple M1', 'Apple M2', 'Apple M3', 'Apple M4',
        'Intel Core i3', 'Intel Core i5', 'Intel Core i7', 'Intel Core i9',
        'AMD Ryzen 3', 'AMD Ryzen 5', 'AMD Ryzen 7', 'AMD Ryzen 9',
      ],
      allowCustomValue: true,
      hintText: 'e.g. Intel Core i7 13th Gen',
    ),
    CategoryFieldOption(
      name: 'RAM',
      predefinedValues: ['4 GB', '8 GB', '16 GB', '32 GB', '64 GB'],
      allowCustomValue: true,
      hintText: 'e.g. 16 GB DDR5',
    ),
    CategoryFieldOption(
      name: 'Storage',
      predefinedValues: ['256 GB SSD', '512 GB SSD', '1 TB SSD', '2 TB SSD', '1 TB HDD'],
      allowCustomValue: true,
      hintText: 'e.g. 512 GB NVMe SSD',
    ),
    CategoryFieldOption(
      name: 'Screen Size',
      predefinedValues: ['13.3"', '14"', '15.6"', '16"', '17.3"'],
      allowCustomValue: true,
      hintText: 'e.g. 15.6 inch',
    ),
    CategoryFieldOption(
      name: 'Graphics Card',
      predefinedValues: ['Integrated', 'RTX 3050', 'RTX 3060', 'RTX 4060', 'RTX 4070', 'RTX 4080'],
      allowCustomValue: true,
      hintText: 'e.g. NVIDIA RTX 4060',
    ),
    CategoryFieldOption(
      name: 'Color',
      predefinedValues: ['Space Gray', 'Silver', 'Black', 'White', 'Blue'],
      allowCustomValue: true,
    ),
  ];

  static const List<CategoryFieldOption> _defaultFields = [
    CategoryFieldOption(
      name: 'Color',
      predefinedValues: ['Black', 'White', 'Silver', 'Grey', 'Blue', 'Red', 'Gold'],
      allowCustomValue: true,
      hintText: 'e.g. Blue',
    ),
    CategoryFieldOption(
      name: 'Material',
      predefinedValues: ['Plastic', 'Metal', 'Aluminum', 'Leather', 'Glass', 'Fabric', 'Wood'],
      allowCustomValue: true,
      hintText: 'e.g. Stainless Steel',
    ),
    CategoryFieldOption(
      name: 'Warranty',
      predefinedValues: ['Brand Warranty', 'Shop Warranty', 'No Warranty', 'Expired'],
      allowCustomValue: false,
    ),
    CategoryFieldOption(
      name: 'Condition Note',
      predefinedValues: ['Like New / Scratchless', 'Minor Scratches', 'Normal Usage Signs', 'Box Packed'],
      allowCustomValue: true,
      hintText: 'e.g. 10/10 condition',
    ),
    CategoryFieldOption(
      name: 'Included Accessories',
      predefinedValues: ['Complete Box & Accessories', 'Accessories Only', 'Device/Item Only'],
      allowCustomValue: true,
      hintText: 'e.g. Original Box with accessories',
    ),
  ];

  /// Returns relevant field options based on the category string (from API response)
  static List<CategoryFieldOption> getFieldsForCategory(String category) {
    final catLower = category.toLowerCase();

    if (catLower.contains('mobile') ||
        catLower.contains('phone') ||
        catLower.contains('tablet') ||
        catLower.contains('ipad')) {
      return _mobileFields;
    } else if (catLower.contains('vehicle') ||
        catLower.contains('car') ||
        catLower.contains('bike') ||
        catLower.contains('motorcycle') ||
        catLower.contains('automobile')) {
      return _vehicleFields;
    } else if (catLower.contains('laptop') ||
        catLower.contains('computer') ||
        catLower.contains('pc') ||
        catLower.contains('desktop')) {
      return _computerFields;
    }

    return _defaultFields;
  }
}
