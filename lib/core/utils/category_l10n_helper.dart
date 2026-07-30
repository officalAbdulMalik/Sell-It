import 'package:flutter/widgets.dart';
import 'package:cell_it/l10n/app_localizations.dart';

class CategoryL10nHelper {
  static String getLocalizedCategory(BuildContext context, String categoryKey) {
    final l10n = AppLocalizations.of(context)!;
    switch (categoryKey) {
      case 'Phones':
        return l10n.catPhones;
      case 'Cars':
        return l10n.catCars;
      case 'Buy Property':
      case 'Buy\nProperty':
        return l10n.catBuyProperty;
      case 'For Rent':
      case 'For\nRent':
        return l10n.catForRent;
      case 'Electronics':
        return l10n.catElectronics;
      case 'Bikes':
        return l10n.catBikes;
      case 'Business':
        return l10n.catBusiness;
      case 'Services':
        return l10n.catServices;
      case 'Pets':
        return l10n.catPets;
      case 'Furniture':
        return l10n.catFurniture;
      case 'Fashion':
        return l10n.catFashion;
      case 'Sports':
        return l10n.catSports;
      case 'Kids':
        return l10n.catKids;
      case 'Other':
        return l10n.catOther;
      default:
        return categoryKey;
    }
  }
}
