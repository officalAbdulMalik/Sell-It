/// Authoritative OLX Pakistan category mapping and classification.
class CategoryMapping {
  /// Complete list of official backend categories in "Main Category > Subcategory" format.
  static const List<String> allCategories = [
    "Mobiles > Mobile Phones",
    "Mobiles > Accessories",
    "Mobiles > Tablets",
    "Mobiles > Smart Watches",
    "Mobiles > Landline Phones",
    "Mobiles > Other Wearables",
    "Mobiles > Mobile Numbers",
    "Vehicles > Cars",
    "Vehicles > Cars Accessories",
    "Vehicles > Spare Parts",
    "Vehicles > Car Care",
    "Vehicles > Rickshaw & Chingchi",
    "Vehicles > Buses, Vans & Trucks",
    "Vehicles > Tractors & Trailers",
    "Vehicles > Oil & Lubricants",
    "Vehicles > Cars on Installments",
    "Vehicles > Other Vehicles",
    "Vehicles > Boats",
    "Property For Sale > Land & Plots",
    "Property For Sale > Houses",
    "Property For Sale > Apartments & Flats",
    "Property For Sale > Shops - Offices - Commercial Space",
    "Property For Sale > Portions & Floors",
    "Property For Rent > Apartments & Flats",
    "Property For Rent > Houses",
    "Property For Rent > Shops - Offices - Commercial Space",
    "Property For Rent > Portions & Floors",
    "Property For Rent > Rooms",
    "Property For Rent > Roommates & Paying Guests",
    "Property For Rent > Vacation Rentals & Guest Houses",
    "Property For Rent > Land & Plots",
    "Electronics & Home Appliances > Computers & Accessories",
    "Electronics & Home Appliances > AC & Coolers",
    "Electronics & Home Appliances > Generators, UPS & Power Solutions",
    "Electronics & Home Appliances > Refrigerators & Freezers",
    "Electronics & Home Appliances > Televisions & Accessories",
    "Electronics & Home Appliances > Games & Entertainment",
    "Electronics & Home Appliances > Kitchen Appliances",
    "Electronics & Home Appliances > Cameras & Accessories",
    "Electronics & Home Appliances > Video-Audios",
    "Electronics & Home Appliances > Other Home Appliances",
    "Electronics & Home Appliances > Fans",
    "Electronics & Home Appliances > Washing Machines & Dryers",
    "Electronics & Home Appliances > Tools & DIY Equipment",
    "Electronics & Home Appliances > Microwaves & Ovens",
    "Electronics & Home Appliances > Sewing Machines",
    "Electronics & Home Appliances > Heaters & Geysers",
    "Electronics & Home Appliances > Water Dispensers",
    "Electronics & Home Appliances > Irons & Steamers",
    "Electronics & Home Appliances > Air Purifiers & Humidifiers",
    "Bikes > Motorcycles",
    "Bikes > Spare Parts",
    "Bikes > Bikes Accessories",
    "Bikes > ATV & Quads",
    "Bikes > Bike Care",
    "Business, Industrial & Agriculture > Other Business & Industry",
    "Business, Industrial & Agriculture > Food & Restaurants",
    "Business, Industrial & Agriculture > Trade & Industrial Machinery",
    "Business, Industrial & Agriculture > Medical & Pharma",
    "Business, Industrial & Agriculture > Business for Sale",
    "Business, Industrial & Agriculture > Construction & Heavy Machinery",
    "Business, Industrial & Agriculture > Agriculture",
    "Services > Other Services",
    "Services > Tuitions & Academies",
    "Services > Home & Office Repair",
    "Services > Car Rental",
    "Services > Domestic Help",
    "Services > Web Development",
    "Services > Drivers & Taxi",
    "Services > Consultancy Services",
    "Services > Construction Services",
    "Services > Electronics & Computer Repair",
    "Services > Travel & Visa",
    "Services > Video & Photography",
    "Services > Architecture & Interior Design",
    "Services > Farm & Fresh Food",
    "Services > Health & Beauty",
    "Services > Movers & Packers",
    "Services > Event Services",
    "Services > Renting Services",
    "Services > Camera Installation",
    "Services > Tailor Services",
    "Services > Car Services",
    "Services > Catering & Restaurant",
    "Services > Insurance Services",
    "Services > Marriage Bureau",
    "Jobs > Other Jobs",
    "Jobs > Online",
    "Jobs > Part Time",
    "Jobs > Sales",
    "Jobs > Restaurants & Hospitality",
    "Jobs > Education",
    "Jobs > Domestic Staff",
    "Jobs > Marketing",
    "Jobs > Customer Service",
    "Jobs > Medical",
    "Jobs > Accounting & Finance",
    "Jobs > Delivery Riders",
    "Jobs > IT & Networking",
    "Jobs > Graphic Design",
    "Jobs > Clerical & Administration",
    "Jobs > Driver",
    "Jobs > Engineering",
    "Jobs > Manufacturing",
    "Jobs > Security",
    "Jobs > Hotels & Tourism",
    "Jobs > Real Estate",
    "Jobs > Content Writing",
    "Jobs > Call Center",
    "Jobs > Internships",
    "Jobs > Advertising & PR",
    "Jobs > Human Resources",
    "Jobs > Architecture & Interior Design",
    "Animals > Hens",
    "Animals > Cats",
    "Animals > Parrots",
    "Animals > Pet Food & Accessories",
    "Animals > Livestock",
    "Animals > Dogs",
    "Animals > Pigeons",
    "Animals > Rabbits",
    "Animals > Fish",
    "Animals > Finches",
    "Animals > Other Birds",
    "Animals > Ducks",
    "Animals > Fertile Eggs",
    "Animals > Other Animals",
    "Animals > Peacocks",
    "Animals > Doves",
    "Animals > Horses",
    "Furniture & Home Decor > Beds & Wardrobes",
    "Furniture & Home Decor > Sofa & Chairs",
    "Furniture & Home Decor > Other Household Items",
    "Furniture & Home Decor > Tables & Dining",
    "Furniture & Home Decor > Office Furniture",
    "Furniture & Home Decor > Home Decoration",
    "Furniture & Home Decor > Kitchen Essentials",
    "Furniture & Home Decor > Garden & Outdoor",
    "Furniture & Home Decor > Home DIY & Renovations",
    "Furniture & Home Decor > Bathroom Accessories",
    "Furniture & Home Decor > Painting & Mirrors",
    "Furniture & Home Decor > Lighting",
    "Furniture & Home Decor > Curtains & Blinds",
    "Furniture & Home Decor > Rugs & Carpets",
    "Furniture & Home Decor > Home Essentials",
    "Fashion & Beauty > Clothes",
    "Fashion & Beauty > Watches",
    "Fashion & Beauty > Skin & Hair",
    "Fashion & Beauty > Wedding",
    "Fashion & Beauty > Footwear",
    "Fashion & Beauty > Jewellery",
    "Fashion & Beauty > Bags",
    "Fashion & Beauty > Fragrance",
    "Fashion & Beauty > Bath & Body",
    "Fashion & Beauty > Makeup",
    "Fashion & Beauty > Fashion Accessories",
    "Fashion & Beauty > Other Fashion",
    "Fashion & Beauty > DIY Jewellery",
    "Books, Sports & Hobbies > Gym & Fitness",
    "Books, Sports & Hobbies > Sports Equipment",
    "Books, Sports & Hobbies > Books & Magazines",
    "Books, Sports & Hobbies > Other Hobbies",
    "Books, Sports & Hobbies > Musical Instruments",
    "Books, Sports & Hobbies > Arts & Crafts",
    "Books, Sports & Hobbies > Camping & Hiking",
    "Books, Sports & Hobbies > Collectables",
    "Books, Sports & Hobbies > Crafts & DIY Supplies",
    "Books, Sports & Hobbies > Calendars",
    "Kids > Toys",
    "Kids > Kids Vehicles",
    "Kids > Baby Gear",
    "Kids > Kids Furniture",
    "Kids > Swings & Slides",
    "Kids > Kids Accessories",
    "Kids > Kids Clothing",
    "Kids > Bath & Diapers",
    "Kids > Books",
  ];

  /// Mapping from UI display category to backend search query and matching keywords
  static const Map<String, List<String>> mapping = {
    'Phones': [
      'mobiles',
      'mobiles > mobile phones',
      'mobiles > accessories',
      'mobiles > tablets',
      'mobiles > smart watches',
      'mobiles > landline phones',
      'mobiles > other wearables',
      'mobiles > mobile numbers',
      'mobiles::mobile phones',
      'mobiles::accessories',
      'smartphone',
      'smartphones',
      'phone',
      'phones',
      'mobile phone',
      'mobile phones',
    ],
    'Cars': [
      'vehicles',
      'vehicles > cars',
      'vehicles > cars accessories',
      'vehicles > spare parts',
      'vehicles > car care',
      'vehicles > rickshaw & chingchi',
      'vehicles > buses, vans & trucks',
      'vehicles > tractors & trailers',
      'vehicles > oil & lubricants',
      'vehicles > cars on installments',
      'vehicles > other vehicles',
      'vehicles > boats',
      'vehicles::cars',
      'car',
      'cars',
      'vehicle',
      'vehicles',
      'automobile',
      'automobiles',
    ],
    'Buy Property': [
      'property for sale',
      'property for sale > land & plots',
      'property for sale > houses',
      'property for sale > apartments & flats',
      'property for sale > shops - offices - commercial space',
      'property for sale > portions & floors',
      'property',
      'buy property',
      'real estate',
      'for sale',
    ],
    'For Rent': [
      'property for rent',
      'property for rent > apartments & flats',
      'property for rent > houses',
      'property for rent > shops - offices - commercial space',
      'property for rent > portions & floors',
      'property for rent > rooms',
      'property for rent > roommates & paying guests',
      'property for rent > vacation rentals & guest houses',
      'property for rent > land & plots',
      'for rent',
      'rent',
      'rental',
      'rentals',
    ],
    'Electronics': [
      'electronics & home appliances',
      'electronics & home appliances > computers & accessories',
      'electronics & home appliances > ac & coolers',
      'electronics & home appliances > generators, ups & power solutions',
      'electronics & home appliances > refrigerators & freezers',
      'electronics & home appliances > televisions & accessories',
      'electronics & home appliances > games & entertainment',
      'electronics & home appliances > kitchen appliances',
      'electronics & home appliances > cameras & accessories',
      'electronics & home appliances > video-audios',
      'electronics & home appliances > other home appliances',
      'electronics & home appliances > fans',
      'electronics & home appliances > washing machines & dryers',
      'electronics & home appliances > tools & diy equipment',
      'electronics & home appliances > microwaves & ovens',
      'electronics & home appliances > sewing machines',
      'electronics & home appliances > heaters & geysers',
      'electronics & home appliances > water dispensers',
      'electronics & home appliances > irons & steamers',
      'electronics & home appliances > air purifiers & humidifiers',
      'electronics',
      'electronic',
      'computers & accessories',
      'video-audios',
      'laptop',
      'laptops',
      'computer peripherals',
      'peripheral',
      'monitor',
      'cable',
      'office setup',
    ],
    'Bikes': [
      'bikes',
      'bikes > motorcycles',
      'bikes > spare parts',
      'bikes > bikes accessories',
      'bikes > atv & quads',
      'bikes > bike care',
      'bikes::motorcycles',
      'bike',
      'motorcycle',
      'motorcycles',
      'motorbike',
      'motorbikes',
      'bicycles',
      'bicycle',
    ],
    'Business': [
      'business, industrial & agriculture',
      'business, industrial & agriculture > other business & industry',
      'business, industrial & agriculture > food & restaurants',
      'business, industrial & agriculture > trade & industrial machinery',
      'business, industrial & agriculture > medical & pharma',
      'business, industrial & agriculture > business for sale',
      'business, industrial & agriculture > construction & heavy machinery',
      'business, industrial & agriculture > agriculture',
      'business',
      'industrial',
      'agriculture',
    ],
    'Services': [
      'services',
      'services > other services',
      'services > tuitions & academies',
      'services > home & office repair',
      'services > car rental',
      'services > domestic help',
      'services > web development',
      'services > drivers & taxi',
      'services > consultancy services',
      'services > construction services',
      'services > electronics & computer repair',
      'services > travel & visa',
      'services > video & photography',
      'services > architecture & interior design',
      'services > farm & fresh food',
      'services > health & beauty',
      'services > movers & packers',
      'services > event services',
      'services > renting services',
      'services > camera installation',
      'services > tailor services',
      'services > car services',
      'services > catering & restaurant',
      'services > insurance services',
      'services > marriage bureau',
      'service',
    ],
    'Pets': [
      'animals',
      'animals > hens',
      'animals > cats',
      'animals > parrots',
      'animals > pet food & accessories',
      'animals > livestock',
      'animals > dogs',
      'animals > pigeons',
      'animals > rabbits',
      'animals > fish',
      'animals > finches',
      'animals > other birds',
      'animals > ducks',
      'animals > fertile eggs',
      'animals > other animals',
      'animals > peacocks',
      'animals > doves',
      'animals > horses',
      'animals::pets',
      'pets',
      'pet',
    ],
    'Furniture': [
      'furniture & home decor',
      'furniture & home decor > beds & wardrobes',
      'furniture & home decor > sofa & chairs',
      'furniture & home decor > other household items',
      'furniture & home decor > tables & dining',
      'furniture & home decor > office furniture',
      'furniture & home decor > home decoration',
      'furniture & home decor > kitchen essentials',
      'furniture & home decor > garden & outdoor',
      'furniture & home decor > home diy & renovations',
      'furniture & home decor > bathroom accessories',
      'furniture & home decor > painting & mirrors',
      'furniture & home decor > lighting',
      'furniture & home decor > curtains & blinds',
      'furniture & home decor > rugs & carpets',
      'furniture & home decor > home essentials',
      'furniture',
      'home decor',
    ],
    'Fashion': [
      'fashion & beauty',
      'fashion & beauty > clothes',
      'fashion & beauty > watches',
      'fashion & beauty > skin & hair',
      'fashion & beauty > wedding',
      'fashion & beauty > footwear',
      'fashion & beauty > jewellery',
      'fashion & beauty > bags',
      'fashion & beauty > fragrance',
      'fashion & beauty > bath & body',
      'fashion & beauty > makeup',
      'fashion & beauty > fashion accessories',
      'fashion & beauty > other fashion',
      'fashion & beauty > diy jewellery',
      'fashion',
      'clothing',
      'apparel',
      'beauty',
    ],
    'Sports': [
      'books, sports & hobbies',
      'books, sports & hobbies > gym & fitness',
      'books, sports & hobbies > sports equipment',
      'books, sports & hobbies > books & magazines',
      'books, sports & hobbies > other hobbies',
      'books, sports & hobbies > musical instruments',
      'books, sports & hobbies > arts & crafts',
      'books, sports & hobbies > camping & hiking',
      'books, sports & hobbies > collectables',
      'books, sports & hobbies > crafts & diy supplies',
      'books, sports & hobbies > calendars',
      'sports',
      'sport',
      'fitness',
    ],
    'Kids': [
      'kids',
      'kids > toys',
      'kids > kids vehicles',
      'kids > baby gear',
      'kids > kids furniture',
      'kids > swings & slides',
      'kids > kids accessories',
      'kids > kids clothing',
      'kids > bath & diapers',
      'kids > books',
      'kid',
      'baby',
      'babies',
      'children',
    ],
  };

  /// Returns the backend main category query parameter for a given UI category name
  static String getBackendCategory(String uiCategory) {
    final clean = uiCategory.replaceAll('\n', ' ').trim();
    switch (clean.toLowerCase()) {
      case 'phones':
      case 'mobiles':
        return 'Mobiles > Mobile Phones';
      case 'cars':
      case 'vehicles':
        return 'Vehicles > Cars';
      case 'buy property':
        return 'Property For Sale';
      case 'for rent':
        return 'Property For Rent';
      case 'electronics':
        return 'Electronics & Home Appliances';
      case 'bikes':
        return 'Bikes';
      case 'business':
        return 'Business, Industrial & Agriculture';
      case 'services':
        return 'Services';
      case 'pets':
      case 'animals':
        return 'Animals';
      case 'furniture':
        return 'Furniture & Home Decor';
      case 'fashion':
        return 'Fashion & Beauty';
      case 'sports':
        return 'Books, Sports & Hobbies';
      case 'kids':
        return 'Kids';
      default:
        return clean;
    }
  }

  /// Checks if an item's category string matches the target UI category
  static bool matchesCategory(String itemCategory, String targetUiCategory) {
    if (itemCategory.isEmpty) return false;
    final itemLower = itemCategory.trim().toLowerCase();
    final targetClean = targetUiCategory.replaceAll('\n', ' ').trim();

    // Direct equality
    if (itemLower == targetClean.toLowerCase()) return true;

    // Check mapping terms
    final matchTerms = mapping[targetClean];
    if (matchTerms != null) {
      for (final term in matchTerms) {
        if (itemLower == term ||
            itemLower.startsWith(term) ||
            itemLower.contains(term) ||
            term.contains(itemLower)) {
          return true;
        }
      }
    }

    // Prefix/Keyword check against main category name
    if (targetClean.toLowerCase() == 'phones' &&
        (itemLower.contains('mobile') || itemLower.contains('phone'))) {
      return true;
    }
    if (targetClean.toLowerCase() == 'cars' &&
        (itemLower.contains('car') || itemLower.contains('vehicle'))) {
      return true;
    }
    if (targetClean.toLowerCase() == 'electronics' &&
        (itemLower.contains('electronic') ||
            itemLower.contains('computer') ||
            itemLower.contains('laptop') ||
            itemLower.contains('audio'))) {
      return true;
    }
    if (targetClean.toLowerCase() == 'fashion' &&
        (itemLower.contains('fashion') ||
            itemLower.contains('beauty') ||
            itemLower.contains('glasses'))) {
      return true;
    }
    if (targetClean.toLowerCase() == 'buy property' &&
        (itemLower.contains('property for sale') || itemLower.contains('sale'))) {
      return true;
    }
    if (targetClean.toLowerCase() == 'for rent' &&
        (itemLower.contains('property for rent') || itemLower.contains('rent'))) {
      return true;
    }
    if (targetClean.toLowerCase() == 'bikes' &&
        (itemLower.contains('bike') || itemLower.contains('motorcycle'))) {
      return true;
    }
    if (targetClean.toLowerCase() == 'pets' &&
        (itemLower.contains('animal') || itemLower.contains('pet'))) {
      return true;
    }
    if (targetClean.toLowerCase() == 'furniture' &&
        (itemLower.contains('furniture') || itemLower.contains('decor'))) {
      return true;
    }
    if (targetClean.toLowerCase() == 'sports' &&
        (itemLower.contains('sport') || itemLower.contains('hobbies') || itemLower.contains('fitness'))) {
      return true;
    }
    if (targetClean.toLowerCase() == 'kids' &&
        (itemLower.contains('kid') || itemLower.contains('baby') || itemLower.contains('toy'))) {
      return true;
    }
    if (targetClean.toLowerCase() == 'services' && itemLower.contains('service')) {
      return true;
    }
    if (targetClean.toLowerCase() == 'business' &&
        (itemLower.contains('business') || itemLower.contains('industry') || itemLower.contains('agriculture'))) {
      return true;
    }

    return false;
  }

  /// Resolves an API category string to a known UI display category label
  static String? resolveKnownCategory(String apiCategory) {
    if (apiCategory.isEmpty) return null;
    final lower = apiCategory.trim().toLowerCase();

    for (final entry in mapping.entries) {
      for (final term in entry.value) {
        if (lower == term ||
            lower.startsWith(term) ||
            lower.contains(term) ||
            term.contains(lower)) {
          return entry.key;
        }
      }
    }

    // Keyword fallback checks
    if (lower.contains('mobile') || lower.contains('phone')) return 'Phones';
    if (lower.contains('vehicle') || lower.contains('car')) return 'Cars';
    if (lower.contains('electronic') ||
        lower.contains('computer') ||
        lower.contains('laptop') ||
        lower.contains('audio') ||
        lower.contains('appliance')) {
      return 'Electronics';
    }
    if (lower.contains('fashion') || lower.contains('beauty')) return 'Fashion';
    if (lower.contains('property for rent') || lower.contains('rent')) return 'For Rent';
    if (lower.contains('property for sale') || lower.contains('property') || lower.contains('estate')) {
      return 'Buy Property';
    }
    if (lower.contains('bike') || lower.contains('motorcycle')) return 'Bikes';
    if (lower.contains('animal') || lower.contains('pet')) return 'Pets';
    if (lower.contains('furniture') || lower.contains('decor')) return 'Furniture';
    if (lower.contains('sport') || lower.contains('fitness') || lower.contains('hobbies')) return 'Sports';
    if (lower.contains('kid') || lower.contains('baby') || lower.contains('child') || lower.contains('toy')) {
      return 'Kids';
    }
    if (lower.contains('service')) return 'Services';
    if (lower.contains('business') || lower.contains('industry') || lower.contains('agriculture')) {
      return 'Business';
    }

    return null;
  }
}
