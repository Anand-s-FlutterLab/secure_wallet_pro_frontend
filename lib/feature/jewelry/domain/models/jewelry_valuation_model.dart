/// Jewelry Valuation Models
/// Represents the data structures for jewelry valuation calculations

class MetalPriceModel {
  final String metal;
  final double price;
  final double pricePerOunce;
  final double pricePerGram;
  final String currency;
  final String unit;
  final DateTime timestamp;
  final String source;
  final bool isStale;

  MetalPriceModel({
    required this.metal,
    required this.price,
    required this.pricePerOunce,
    required this.pricePerGram,
    required this.currency,
    required this.unit,
    required this.timestamp,
    required this.source,
    required this.isStale,
  });

  factory MetalPriceModel.fromJson(Map<String, dynamic> json) {
    return MetalPriceModel(
      metal: json['metal']?.toString() ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      pricePerOunce: (json['pricePerOunce'] as num?)?.toDouble() ?? 0.0,
      pricePerGram: (json['pricePerGram'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency']?.toString() ?? 'INR',
      unit: json['unit']?.toString() ?? 'gram',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
      source: json['source']?.toString() ?? '',
      isStale: json['isStale'] as bool? ?? false,
    );
  }
}

class AllPricesModel {
  final MetalPriceModel? gold;
  final MetalPriceModel? silver;
  final String unit;
  final String currency;
  final DateTime timestamp;

  AllPricesModel({
    this.gold,
    this.silver,
    required this.unit,
    required this.currency,
    required this.timestamp,
  });

  factory AllPricesModel.fromJson(Map<String, dynamic> json) {
    return AllPricesModel(
      gold: json['gold'] != null
          ? MetalPriceModel.fromJson(json['gold'] as Map<String, dynamic>)
          : null,
      silver: json['silver'] != null
          ? MetalPriceModel.fromJson(json['silver'] as Map<String, dynamic>)
          : null,
      unit: json['unit']?.toString() ?? 'gram',
      currency: json['currency']?.toString() ?? 'INR',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
    );
  }
}

class MakingCharges {
  final String type; // 'flat' or 'per_gram'
  final double amount;

  MakingCharges({
    required this.type,
    required this.amount,
  });

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'amount': amount,
    };
  }

  factory MakingCharges.fromJson(Map<String, dynamic> json) {
    return MakingCharges(
      type: json['type']?.toString() ?? 'flat',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class JewelryInput {
  final String metalType; // 'gold' or 'silver'
  final String purity; // e.g., '24k', '22k', '92.5'
  final double weight; // in grams
  final double? wastagePercent;
  final MakingCharges? makingCharges;
  final double? additionalStonesValue;
  final double? taxPercent;
  final String priceUnit; // 'gram' or 'ounce'
  final String currency; // e.g., 'INR'

  JewelryInput({
    required this.metalType,
    required this.purity,
    required this.weight,
    this.wastagePercent,
    this.makingCharges,
    this.additionalStonesValue,
    this.taxPercent,
    this.priceUnit = 'gram',
    this.currency = 'INR',
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'metalType': metalType,
      'purity': purity,
      'weight': weight,
      'priceUnit': priceUnit,
      'currency': currency,
    };

    if (wastagePercent != null) {
      json['wastagePercent'] = wastagePercent;
    }
    if (makingCharges != null) {
      json['makingCharges'] = makingCharges!.toJson();
    }
    if (additionalStonesValue != null) {
      json['additionalStonesValue'] = additionalStonesValue;
    }
    if (taxPercent != null) {
      json['taxPercent'] = taxPercent;
    }

    return json;
  }
}

class ValuationBreakdown {
  final double metalValue;
  final double wastage;
  final double makingCharges;
  final double stones;
  final double subtotal;
  final double tax;
  final double total;

  ValuationBreakdown({
    required this.metalValue,
    required this.wastage,
    required this.makingCharges,
    required this.stones,
    required this.subtotal,
    required this.tax,
    required this.total,
  });

  factory ValuationBreakdown.fromJson(Map<String, dynamic> json) {
    return ValuationBreakdown(
      metalValue: (json['metalValue'] as num?)?.toDouble() ?? 0.0,
      wastage: (json['wastage'] as num?)?.toDouble() ?? 0.0,
      makingCharges: (json['makingCharges'] as num?)?.toDouble() ?? 0.0,
      stones: (json['stones'] as num?)?.toDouble() ?? 0.0,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      tax: (json['tax'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class JewelryValuationModel {
  final JewelryInput input;
  final MetalPriceModel metalPrice;
  final ValuationBreakdown breakdown;
  final double finalValue;
  final String currency;
  final DateTime calculatedAt;

  JewelryValuationModel({
    required this.input,
    required this.metalPrice,
    required this.breakdown,
    required this.finalValue,
    required this.currency,
    required this.calculatedAt,
  });

  factory JewelryValuationModel.fromJson(Map<String, dynamic> json) {
    final inputData = json['input'] as Map<String, dynamic>;
    final metalPriceData = json['metalPrice'] as Map<String, dynamic>;
    final breakdownData = json['breakdown'] as Map<String, dynamic>;
    final summaryData = json['summary'] as Map<String, dynamic>? ?? {};

    return JewelryValuationModel(
      input: JewelryInput(
        metalType: inputData['metalType']?.toString() ?? '',
        purity: inputData['purity']?.toString() ?? '',
        weight: (inputData['weight'] as num?)?.toDouble() ?? 0.0,
        wastagePercent: (inputData['wastagePercent'] as num?)?.toDouble(),
        makingCharges: inputData['makingCharges'] != null
            ? MakingCharges.fromJson(inputData['makingCharges'] as Map<String, dynamic>)
            : null,
        additionalStonesValue: (inputData['additionalStonesValue'] as num?)?.toDouble(),
        taxPercent: (inputData['taxPercent'] as num?)?.toDouble(),
        priceUnit: inputData['priceUnit']?.toString() ?? 'gram',
        currency: inputData['currency']?.toString() ?? 'INR',
      ),
      metalPrice: MetalPriceModel.fromJson(metalPriceData),
      breakdown: ValuationBreakdown.fromJson(breakdownData),
      finalValue: (summaryData['finalValue'] as num?)?.toDouble() ?? 0.0,
      currency: summaryData['currency']?.toString() ?? 'INR',
      calculatedAt: summaryData['calculatedAt'] != null
          ? DateTime.parse(summaryData['calculatedAt'] as String)
          : DateTime.now(),
    );
  }
}

class PurityOption {
  final String value;
  final String label;
  final double multiplier;
  final String percentage;

  PurityOption({
    required this.value,
    required this.label,
    required this.multiplier,
    required this.percentage,
  });

  factory PurityOption.fromJson(Map<String, dynamic> json) {
    return PurityOption(
      value: json['value']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      multiplier: (json['multiplier'] as num?)?.toDouble() ?? 0.0,
      percentage: json['percentage']?.toString() ?? '',
    );
  }
}

class PurityOptionsResponse {
  final String metalType;
  final List<PurityOption> options;

  PurityOptionsResponse({
    required this.metalType,
    required this.options,
  });

  factory PurityOptionsResponse.fromJson(Map<String, dynamic> json) {
    final optionsList = json['options'] as List<dynamic>? ?? [];
    return PurityOptionsResponse(
      metalType: json['metalType']?.toString() ?? '',
      options: optionsList
          .map((opt) => PurityOption.fromJson(opt as Map<String, dynamic>))
          .toList(),
    );
  }
}

