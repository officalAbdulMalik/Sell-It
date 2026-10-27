import 'package:cell_it/l10n/app_localizations.dart';

/// Field names and preset values in [CategoryFieldsConfig] are saved to the
/// listing in English; these give the text to show for them. Model numbers,
/// sizes and brand names have no entry and are shown as they are.
class CategoryFieldL10n {
  static String name(AppLocalizations l10n, String name) {
    return _names(l10n)[name] ?? name;
  }

  static String value(AppLocalizations l10n, String value) {
    return _values(l10n)[value] ?? value;
  }

  /// "e.g. 256 GB" -> localized "e.g." prefix, example kept as is.
  static String hint(AppLocalizations l10n, String hint) {
    const prefix = 'e.g. ';
    if (!hint.startsWith(prefix)) return hint;
    return l10n.exampleHint(hint.substring(prefix.length));
  }

  static Map<String, String> _names(AppLocalizations l10n) => {
    'Brand': l10n.fieldBrand,
    'Model': l10n.fieldModel,
    'Storage': l10n.fieldStorage,
    'RAM': l10n.fieldRam,
    'Color': l10n.fieldColor,
    'Battery Health': l10n.fieldBatteryHealth,
    'SIM Type': l10n.fieldSimType,
    'Warranty': l10n.fieldWarranty,
    'PTA Status': l10n.fieldPtaStatus,
    'Accessories Included': l10n.fieldAccessoriesIncluded,
    'Year': l10n.fieldYear,
    'Fuel Type': l10n.fieldFuelType,
    'Transmission': l10n.fieldTransmission,
    'Mileage / KM': l10n.fieldMileage,
    'Registration City': l10n.fieldRegistrationCity,
    'Assembly': l10n.fieldAssembly,
    'Engine Capacity (cc)': l10n.fieldEngineCapacity,
    'Processor': l10n.fieldProcessor,
    'Screen Size': l10n.fieldScreenSize,
    'Graphics Card': l10n.fieldGraphicsCard,
    'Material': l10n.fieldMaterial,
    'Condition Note': l10n.fieldConditionNote,
    'Included Accessories': l10n.fieldIncludedAccessories,
    'Memory': l10n.fieldMemory,
    'Screen Condition': l10n.fieldScreenCondition,
    'Body Condition': l10n.fieldBodyCondition,
    'Condition': l10n.fieldCondition,
    'Category': l10n.fieldCategory,
    'Price': l10n.fieldPrice,
    'Title': l10n.fieldTitle,
    'Description': l10n.description,
  };

  static Map<String, String> _values(AppLocalizations l10n) => {
    'Black': l10n.colorBlack,
    'White': l10n.colorWhite,
    'Silver': l10n.colorSilver,
    'Gray': l10n.colorGrey,
    'Grey': l10n.colorGrey,
    'Space Gray': l10n.colorSpaceGray,
    'Gold': l10n.colorGold,
    'Blue': l10n.colorBlue,
    'Green': l10n.colorGreen,
    'Purple': l10n.colorPurple,
    'Red': l10n.colorRed,
    'Brown': l10n.colorBrown,
    'Below 80%': l10n.valueBelow80,
    'Physical SIM': l10n.valuePhysicalSim,
    'Dual SIM': l10n.valueDualSim,
    'eSIM + Physical SIM': l10n.valueEsimPhysicalSim,
    'Dual eSIM': l10n.valueDualEsim,
    'Under Brand Warranty': l10n.valueUnderBrandWarranty,
    'Brand Warranty': l10n.valueBrandWarranty,
    'Shop Warranty': l10n.valueShopWarranty,
    'Expired': l10n.valueExpired,
    'No Warranty': l10n.valueNoWarranty,
    'Approved': l10n.valueApproved,
    'CPID Approved': l10n.valueCpidApproved,
    'Box & Charger': l10n.valueBoxCharger,
    'Box Only': l10n.valueBoxOnly,
    'Charger Only': l10n.valueChargerOnly,
    'Phone Only': l10n.valuePhoneOnly,
    'Older': l10n.valueOlder,
    'Petrol': l10n.valuePetrol,
    'Diesel': l10n.valueDiesel,
    'Hybrid': l10n.valueHybrid,
    'Electric': l10n.valueElectric,
    'Automatic': l10n.valueAutomatic,
    'Manual': l10n.valueManual,
    'Lahore': l10n.cityLahore,
    'Karachi': l10n.cityKarachi,
    'Islamabad': l10n.cityIslamabad,
    'Rawalpindi': l10n.cityRawalpindi,
    'Un-registered': l10n.valueUnregistered,
    'Local': l10n.valueLocal,
    'Imported': l10n.valueImported,
    'Integrated': l10n.valueIntegrated,
    'Plastic': l10n.valuePlastic,
    'Metal': l10n.valueMetal,
    'Aluminum': l10n.valueAluminum,
    'Leather': l10n.valueLeather,
    'Glass': l10n.valueGlass,
    'Fabric': l10n.valueFabric,
    'Wood': l10n.valueWood,
    'Like New / Scratchless': l10n.valueLikeNewScratchless,
    'Minor Scratches': l10n.valueMinorScratches,
    'Normal Usage Signs': l10n.valueNormalUsage,
    'Box Packed': l10n.valueBoxPacked,
    'Complete Box & Accessories': l10n.valueCompleteBox,
    'Accessories Only': l10n.valueAccessoriesOnly,
    'Device/Item Only': l10n.valueDeviceOnly,
  };
}
